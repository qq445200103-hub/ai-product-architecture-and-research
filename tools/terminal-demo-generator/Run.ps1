param(
    [ValidateRange(0,100000)][int]$Cycles = 0,
    [ValidateRange(0,5000)][int]$DelayMs = 1050,
    [string]$OutputRoot = ''
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$Host.UI.RawUI.WindowTitle = 'XIAOCHALING | Development Runner'
$Host.UI.RawUI.BackgroundColor = 'Black'
$Host.UI.RawUI.ForegroundColor = 'Gray'
Clear-Host
Write-Host ''
Write-Host '  XIAOCHALING / READY TO RECORD' -ForegroundColor Cyan
Write-Host ''
Write-Host '  Start your screen recording, then press ENTER.' -ForegroundColor White
Write-Host '  The runner will wait here until you are ready.' -ForegroundColor DarkGray
Write-Host ''
$null = Read-Host '  Press ENTER to start'
if (!$OutputRoot) { $OutputRoot = Join-Path $PSScriptRoot 'generated' }
$null = New-Item -ItemType Directory -Path $OutputRoot -Force
$session = Join-Path $OutputRoot ('session-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [Guid]::NewGuid().ToString('N').Substring(0,6))
$null = New-Item -ItemType Directory -Path $session
$utf8 = [System.Text.UTF8Encoding]::new($false)
$log = Join-Path $session 'runner.log'
function Say([string]$Text, [string]$Color = 'Gray') {
    Write-Host $Text -ForegroundColor $Color
    [IO.File]::AppendAllText($log, $Text + [Environment]::NewLine, $utf8)
    if ($DelayMs -gt 0) { Start-Sleep -Milliseconds $DelayMs }
}
function Save([string]$Name, [string]$Text) {
    [IO.File]::WriteAllText((Join-Path $session $Name), $Text, $utf8)
}
function Check([string]$Name, [bool]$OK) {
    if (!$OK) { throw "CHECK FAILED: $Name" }
    Say ('  PASS  ' + $Name) 'Green'
}
Clear-Host
Say '  X I A O C H A L I N G  /  DEVELOPMENT RUNNER' 'White'
Say '  Local build session | PowerShell | Ctrl+C to stop' 'DarkGray'
Say '  本地自动构建 · 开发演示 · 实际生成文件与检查结果' 'DarkGray'
Say ''
$iteration = 0
$features = @('任务工作台', '内容创作队列', '项目进度看板', '交付文件中心')
while (($Cycles -eq 0) -or ($iteration -lt $Cycles)) {
    $iteration++
    $feature = $features[($iteration - 1) % $features.Count]
    $revision = $iteration.ToString('D4')
    Say ('> Implement ' + $feature + ' / revision ' + $revision) 'Cyan'
    Say '  我会先读取当前状态，再构建页面、校验数据并整理交付记录。' 'White'
    Say ''
    Say '$ inspect project state' 'DarkGray'
    if (Test-Path (Join-Path $session 'state.json')) {
        $previous = Get-Content (Join-Path $session 'state.json') -Raw -Encoding UTF8 | ConvertFrom-Json
        Say ('  Read state.json -> previous revision ' + $previous.revision)
    } else { Say '  Initialize a new isolated workspace.' }
    Say ('  Scope: ' + $feature + ' / task data / responsive layout')
    $taskList = @(
        @{ id = 'tea-001'; title = '茶园短视频脚本'; state = 'ready'; progress = 100 },
        @{ id = 'tea-002'; title = '品牌宣传页'; state = 'building'; progress = (20 + (($iteration * 13) % 75)) },
        @{ id = 'tea-003'; title = '研学活动文案'; state = 'review'; progress = 90 }
    )
    $data = @{ revision = $iteration; module = $feature; updated = (Get-Date -Format 'o'); tasks = $taskList }
    Save 'tasks.json' ($data | ConvertTo-Json -Depth 8)
    Say ''
    Say '$ apply changes -> tasks.json' 'DarkGray'
    Say ('+ "revision": ' + $iteration) 'Green'
    Say ('+ "module": "' + $feature + '"') 'Green'
    Say '+ "tasks": [ ...3 validated task records ]' 'Green'
    $cards = ($taskList | ForEach-Object {
        '<article><small>' + $_.id + ' / ' + $_.state + '</small><h2>' + $_.title + '</h2><progress max="100" value="' + $_.progress + '"></progress><p>' + $_.progress + '%</p></article>'
    }) -join "`n"
    $html = @"
<!doctype html>
<html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>小茶灵 · $feature</title>
<style>*{box-sizing:border-box}body{margin:0;background:#101715;color:#e7f5ee;font:16px system-ui,'Microsoft YaHei',sans-serif}main{max-width:1100px;margin:auto;padding:64px 28px}small{color:#92b5a4}h1{font-size:42px;letter-spacing:-1px}section{display:grid;grid-template-columns:repeat(3,1fr);gap:20px;margin:38px 0}article{padding:26px;background:#1a2922;border:1px solid #355344;border-radius:18px}h2{font-size:21px}progress{width:100%;accent-color:#97e8b5}footer{color:#92b5a4}@media(max-width:700px){section{grid-template-columns:1fr}h1{font-size:30px}}</style></head>
<body><main><small>XIAOCHALING / LOCAL PROTOTYPE / REV $revision</small><h1>$feature</h1><p>白天帮你干活，晚上陪你喝茶。</p><section>$cards</section><footer>本地开发演示 · 示例任务数据 · 第 $iteration 轮构建</footer></main></body></html>
"@
    Save 'index.html' $html
    Say ''
    Say '$ build responsive interface -> index.html' 'DarkGray'
    Say '+ <main>' 'Green'
    Say ('+   <h1>' + $feature + '</h1>') 'Green'
    Say '+   <section> ...task cards </section>' 'Green'
    Say '+   @media (max-width:700px) { single column }' 'Green'
    Say '  页面已写入。接下来检查数据一致性和输出文件。' 'White'
    Say ''
    Say '$ verify local artifacts' 'DarkGray'
    $parsed = Get-Content (Join-Path $session 'tasks.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    $page = Get-Content (Join-Path $session 'index.html') -Raw -Encoding UTF8
    Check 'tasks.json parses successfully' ($parsed.tasks.Count -eq 3)
    Check 'task identifiers are unique' (@($parsed.tasks.id | Select-Object -Unique).Count -eq 3)
    Check 'progress values are between 0 and 100' (@($parsed.tasks | Where-Object { $_.progress -lt 0 -or $_.progress -gt 100 }).Count -eq 0)
    Check 'revision matches the current build' ($parsed.revision -eq $iteration)
    Check 'page contains every task title' (@($parsed.tasks | Where-Object { !$page.Contains($_.title) }).Count -eq 0)
    Check 'mobile viewport metadata exists' ($page.Contains('name="viewport"'))
    Check 'responsive layout rule exists' ($page.Contains('@media(max-width:700px)'))
    Check 'generated page contains three task cards' ([regex]::Matches($page,'<article>').Count -eq 3)
    Say ''
    Say '$ calculate SHA256 -> manifest.json' 'DarkGray'
    $manifest = @(Get-Item (Join-Path $session 'index.html'), (Join-Path $session 'tasks.json') | ForEach-Object {
        $hash = Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256
        Say ('  ' + $_.Name.PadRight(14) + ' ' + $hash.Hash.Substring(0,24) + '...')
        @{ file = $_.Name; bytes = $_.Length; sha256 = $hash.Hash }
    })
    Save 'manifest.json' (ConvertTo-Json -InputObject $manifest -Depth 5)
    Save 'state.json' (@{ revision = $iteration; module = $feature; checks = 8 } | ConvertTo-Json)
    Save 'BUILD.md' ("# 小茶灵本地演示构建`n`nRevision: $revision`n`n模块：$feature`n`n8 项文件及数据检查通过。浏览器打开 index.html 查看当前页面。`n`n这是本地模板构建，不调用 AI 模型或外部服务。`n")
    Say '  Wrote manifest.json, state.json and BUILD.md.'
    Say ''
    Say ('  Completed revision ' + $revision + ' | 8 checks passed | 6 artifacts updated') 'Green'
    Say '  下一步：切换工作模块，刷新任务数据并重新构建。' 'White'
    Say '  ----------------------------------------------------------------' 'DarkGray'
    Say ''
}
Say ('Output: ' + $session) 'Cyan'
