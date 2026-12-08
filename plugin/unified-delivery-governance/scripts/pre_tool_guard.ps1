# pre_tool_guard.ps1 — Bat Khoa An Toan v3.9.3 Runtime Guard (Fail-Closed 1B)
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$sr = New-Object System.IO.StreamReader([Console]::OpenStandardInput(), [System.Text.Encoding]::UTF8)
$inputJson = $sr.ReadToEnd().TrimStart([char]0xFEFF)
if ([string]::IsNullOrWhiteSpace($inputJson)) { Write-Output '{"decision":"allow","reason":"No payload"}'; exit 0 }

function Send-Decision([string]$dec, [string]$msg) {
    Write-Output (@{ decision = $dec; reason = $msg } | ConvertTo-Json -Compress)
    exit 0
}
function Norm-Path([string]$p, [string]$base) {
    if ([string]::IsNullOrWhiteSpace($p)) { return "" }
    $cand = if ([System.IO.Path]::IsPathRooted($p) -or [string]::IsNullOrWhiteSpace($base)) { $p } else { Join-Path $base $p }
    try { $cand = [System.IO.Path]::GetFullPath($cand) } catch {}
    return ($cand -replace '\\', '/').TrimEnd('/').ToLowerInvariant()
}

try {
    $payload = $inputJson | ConvertFrom-Json
    $tool = [string]$payload.toolCall.name
    $a = $payload.toolCall.args
    $wsRaw = if ($payload.cwd) { [string]$payload.cwd } elseif ($payload.workspacePaths -and $payload.workspacePaths.Count -gt 0) { [string]$payload.workspacePaths[0] } else { "" }
    $ws = Norm-Path $wsRaw ""
    $artDir = Norm-Path ([string]$payload.artifactDirectoryPath) ""
    $lastIn = [string]$payload.lastUserInput
    $targetRaw = if ($a.Path) { [string]$a.Path } elseif ($a.TargetFile) { [string]$a.TargetFile } else { "" }
    $target = Norm-Path $targetRaw $wsRaw
    $cmd = [string]$a.CommandLine

    # 1. Global Sensitive Paths Guard (All workspaces)
    if ($target -and ($target -match '/\.git/(config|head|hooks)(/|$)' -or $target -match '/(system32|windows)(/|$)' -or $target -match '(^|/)\.env(\..+)?$')) {
        Send-Decision "deny" "Vi pham vung he thong nhay cam ($targetRaw)."
    }
    if ($cmd -and ($cmd -match '(?i)(Format-Volume|System32|\.git[/\\](config|HEAD))')) {
        Send-Decision "deny" "Lenh cham vung he thong nhay cam."
    }

    $hasConsent = $lastIn -match '(?i)(\b(duy\u1EC7t|duyet|proceed|go|ch\u1ED1t|chot|approve|approved)\b|/build)'
    $qPath = if ($wsRaw) { Join-Path $wsRaw ".planning_quarantine" } else { "" }
    $jPath = if ($wsRaw) { Join-Path $wsRaw ".slice_journal" } else { "" }
    $cPath = if ($wsRaw) { Join-Path $wsRaw "docs\constitution.md" } else { "" }
    $isWriteTool = $tool -in @("write_file", "edit_file", "write_to_file", "replace_file_content")

    # 2. Planning Quarantine Guard (.planning_quarantine ACTIVE)
    if ($qPath -and (Test-Path $qPath)) {
        if ($isWriteTool) {
            $isPlanDoc = ($artDir -and $target.StartsWith($artDir)) -or ($target -match '/antigravity/brain/') -or
                         ($ws -and $target.StartsWith("$ws/scratch/")) -or ($target -match '/(spec\.md|implementation_plan\.md|\.planning_quarantine)$')
            $isUnlock = $hasConsent -and ($target -match '/(\.slice_journal|\.owner_approved)$')
            if ($isPlanDoc -or $isUnlock) { Send-Decision "allow" "Hop le trong pha hoach dinh." }
            Send-Decision "deny" "Quarantine ACTIVE (.planning_quarantine): Cam sua tep du an khi chua co lenh Duyet tu Owner."
        }
        if ($tool -eq "run_command" -and $cmd -match '(?i)\b(Set-Content|Add-Content|Out-File|New-Item|Remove-Item|Move-Item|Copy-Item|git\s+(commit|apply|checkout|reset)|pip\s+install|npm\s+install)\b') {
            if ($hasConsent -and $cmd -match '\.planning_quarantine') { Send-Decision "allow" "Go co cach ly sau khi Owner duyet." }
            Send-Decision "deny" "Quarantine ACTIVE: Cam chay lenh bien doi du an trong pha hoach dinh."
        }
        Send-Decision "allow" "Lenh doc khao sat trong pha hoach dinh."
    }

    # 3. Scope Check: Apply Strict 1B Only to Bat Khoa Governed Workspaces
    $isGoverned = ($wsRaw -ne "") -and ((Test-Path $cPath) -or (Test-Path $jPath))
    if (-not $isGoverned) { Send-Decision "allow" "Thu muc ngoai quan tri Bat Khoa." }

    # 4. Strict Fail-Closed Allowlist Guard (Option 1B)
    $journal = if (Test-Path $jPath) { try { Get-Content $jPath -Raw | ConvertFrom-Json } catch { $null } } else { $null }
    $hasActiveSlice = ($null -ne $journal) -and ($journal.status -eq "IN_PROGRESS") -and ($null -ne $journal.active_allowlist) -and ($journal.active_allowlist.Count -gt 0)

    if ($isWriteTool) {
        if (-not $target) { Send-Decision "deny" "Chot 1B (Fail-Closed): Thieu duong dan tep dich." }
        $isExempt = ($artDir -and $target.StartsWith($artDir)) -or ($target -match '/antigravity/brain/') -or
                    ($ws -and $target.StartsWith("$ws/scratch/")) -or ($target -match '/(spec\.md|implementation_plan\.md|\.planning_quarantine)$')
        if ($isExempt) { Send-Decision "allow" "Vung tai lieu hoach dinh / scratch." }

        if ($target -eq "$ws/.slice_journal" -or $target -eq "$ws/.owner_approved") {
            $newText = if ($a.Content) { [string]$a.Content } else { [string]$a.Replacement }
            $isClosing = $newText -match '"status"\s*:\s*"COMPLETED"' -or $newText -match '"active_allowlist"\s*:\s*\[\s*\]'
            if ($isClosing -or $hasConsent) { Send-Decision "allow" "Cap nhat trang thai slice hop le." }
            Send-Decision "deny" "Chot 1B: Chi duoc mo hoac mo rong active_allowlist khi co phan hoi Duyet truc tiep tu Owner."
        }

        if (-not $hasActiveSlice) { Send-Decision "deny" "Chot 1B (Fail-Closed): Chua co active_allowlist dang IN_PROGRESS trong .slice_journal." }
        foreach ($item in $journal.active_allowlist) {
            $al = Norm-Path ([string]$item) $wsRaw
            if ($al -and ($target -eq $al -or $target.StartsWith("$al/"))) { Send-Decision "allow" "Khop active_allowlist (v3.9.3 Guard 1B)." }
        }
        Send-Decision "deny" "Chot 1B (Fail-Closed): Tep '$targetRaw' nam ngoai active_allowlist cua lat cat hien tai."
    }

    if ($tool -eq "run_command" -and (-not $hasActiveSlice)) {
        if ($cmd -match '(?i)\b(Set-Content|Add-Content|Out-File|New-Item|Remove-Item|Move-Item|Copy-Item|git\s+(commit|apply|checkout|reset))\b' -and ($cmd -notmatch 'scratch[/\\]')) {
            Send-Decision "deny" "Chot 1B (Fail-Closed): Chua co active_allowlist, cam dung shell bien doi tep du an."
        }
    }
    Send-Decision "allow" "Thao tac hop le."
}
catch {
    Send-Decision "deny" "Chot 1B (Fail-Closed): Loi doc payload kiem soat ($($_.Exception.Message))."
}
