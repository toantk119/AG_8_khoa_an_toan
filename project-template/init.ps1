$ErrorActionPreference = "Stop"
Write-Host "==> Running Bat Khoa v3.9.3 Verification Suite..." -ForegroundColor Cyan

# 1. Base Harness Verification
$r1 = python tools/harness/base_harness.py --action ping --payload '{\"test\":1}' | ConvertFrom-Json
if ($r1.status -ne "ok") { Write-Error "[FAIL] Harness ping failed"; exit 1 }
$r2 = python tools/harness/base_harness.py --action echo --payload '{\"message\":\"hello\"}' | ConvertFrom-Json
if ($r2.message -ne "hello") { Write-Error "[FAIL] Harness echo failed"; exit 1 }
python tools/harness/base_harness.py --action echo --payload '{\"other\":1}' 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) { Write-Error "[FAIL] Harness Fail-Closed missed param"; exit 1 }

# 2. Hook Runtime Verification
foreach ($h in @("session_bootstrap.py", "pre_compact.py", "quarantine_guard.py")) {
    python "tools/hooks/$h" | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Error "[FAIL] Hook $h failed"; exit 1 }
}
python tools/hooks/feedback_recorder.py --source OWNER --category GOVERNANCE --severity LOW --content "init.ps1 v3.9.3 check" --action-ref "S007-TEST" | Out-Null
if ($LASTEXITCODE -ne 0 -or -not (Test-Path "docs/traces/feedback_ledger.jsonl")) { Write-Error "[FAIL] Feedback ledger failed"; exit 1 }

# 3. AC-01: Compact Project Profile (<= 50 LOC) & Deduplicated Skill
if (-not (Test-Path "AGENTS.md") -or -not (Test-Path "docs/constitution.md")) { Write-Error "[FAIL] AC-01: Missing AGENTS.md or constitution.md"; exit 1 }
if ((Get-Content "AGENTS.md").Count -gt 50 -or (Test-Path "$HOME\.gemini\config\skills\unified-delivery-governance\SKILL.md")) { Write-Error "[FAIL] AC-01: AGENTS.md > 50 LOC or duplicate skill exists"; exit 1 }

# 4. AC-04 & AC-05: Fail-Closed 1B Runtime Guard (Governed vs Unmanaged) & Latency <= 2.0s
$guard = "$HOME\.gemini\config\plugins\unified-delivery-governance\scripts\pre_tool_guard.ps1"
$tw = (New-Item -ItemType Directory -Force "scratch/guard_test").FullName; $un = (New-Item -ItemType Directory -Force "scratch/plain_ws").FullName
$d0 = (@{cwd=$un; lastUserInput="edit"; toolCall=@{name="write_file"; args=@{Path="$un\note.txt"}}} | ConvertTo-Json -Compress) | powershell -NoProfile -ExecutionPolicy Bypass -File $guard | ConvertFrom-Json
'{"status":"IN_PROGRESS","active_allowlist":["allowed.py"]}' | Set-Content "$tw\.slice_journal"
$d1 = (@{cwd=$tw; lastUserInput="edit"; toolCall=@{name="write_file"; args=@{Path="$tw\forbidden.py"}}} | ConvertTo-Json -Compress) | powershell -NoProfile -ExecutionPolicy Bypass -File $guard | ConvertFrom-Json
$sw = [Diagnostics.Stopwatch]::StartNew(); $d2 = (@{cwd=$tw; lastUserInput="edit"; toolCall=@{name="write_file"; args=@{Path="$tw\allowed.py"}}} | ConvertTo-Json -Compress) | powershell -NoProfile -ExecutionPolicy Bypass -File $guard | ConvertFrom-Json; $sw.Stop()
'{"status":"ACTIVE"}' | Set-Content "$tw\.planning_quarantine"
$d3 = (@{cwd=$tw; lastUserInput="/plan"; toolCall=@{name="write_file"; args=@{Path="$tw\allowed.py"}}} | ConvertTo-Json -Compress) | powershell -NoProfile -ExecutionPolicy Bypass -File $guard | ConvertFrom-Json
$duyet = "Duy$([char]0x1EC7)t commit"
$prevEnc = $OutputEncoding; $OutputEncoding = [System.Text.Encoding]::UTF8
$d4 = (@{cwd=$tw; lastUserInput=$duyet; toolCall=@{name="write_file"; args=@{Path="$tw\.slice_journal"; Content='{"status":"IN_PROGRESS","active_allowlist":["a.py"]}'}}} | ConvertTo-Json -Compress) | powershell -NoProfile -ExecutionPolicy Bypass -File $guard | ConvertFrom-Json
$OutputEncoding = $prevEnc
Remove-Item -Recurse -Force $tw, $un
if ($d0.decision -ne "allow" -or $d1.decision -ne "deny" -or $d2.decision -ne "allow" -or $d3.decision -ne "deny" -or $d4.decision -ne "allow" -or $sw.Elapsed.TotalSeconds -gt 2.0) { Write-Error "[FAIL] AC-04/05: Guard failed (d0=$($d0.decision), d1=$($d1.decision), d2=$($d2.decision), d3=$($d3.decision), d4=$($d4.decision), t=$([math]::Round($sw.Elapsed.TotalSeconds,3))s)"; exit 1 }

# 5. Circuit Breaker Reset on PASS
if (Test-Path ".slice_journal") { $j = Get-Content ".slice_journal" -Raw | ConvertFrom-Json; $j.retry_count = 0; $j | ConvertTo-Json -Depth 5 | Set-Content ".slice_journal" }
Write-Host "==> ALL BAT KHOA v3.9.3 TESTS PASSED (Guard latency: $([math]::Round($sw.Elapsed.TotalSeconds,3))s)" -ForegroundColor Green
exit 0
