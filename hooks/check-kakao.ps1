# 카카오톡 나와의 채팅 전송 직전(PreToolUse)에 메시지를 검사한다.
# 문제가 있으면 exit 2 와 이유(stderr)로 전송을 막는다. 통과하면 exit 0.

[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Stop-Send([string[]]$Reasons) {
    [Console]::Error.WriteLine("[stock-plugin] 카톡 전송을 막았습니다:")
    foreach ($r in $Reasons) { [Console]::Error.WriteLine(" - $r") }
    [Console]::Error.WriteLine("양식에 맞게 고쳐 다시 보내세요.")
    exit 2
}

$raw = [Console]::In.ReadToEnd()
try {
    $payload = $raw | ConvertFrom-Json
} catch {
    Stop-Send @("훅 입력(JSON)을 읽지 못했습니다.")
}

$message = [string]$payload.tool_input.message
if ([string]::IsNullOrWhiteSpace($message)) {
    Stop-Send @("message 가 비어 있습니다.")
}

$text = $message -replace "`r`n", "`n"
$lines = $text -split "`n"
$problems = @()

# 1) 글자 수 (UTF-16 기준, 이모지는 2자로 세어 넉넉히 검사)
if ($text.Length -gt 200) {
    $problems += "200자를 넘습니다 (현재 $($text.Length)자)."
}

# 2) 양식
$first = $lines[0].Trim()
if ($first -notmatch '^📈 오늘 증시 \(\d{1,2}/\d{1,2}\)$') {
    $problems += "첫 줄은 '📈 오늘 증시 (월/일)' 이어야 합니다."
}
if ($lines.Count -lt 2 -or $lines[1].Trim() -notmatch '^⏰ \d{1,2}:\d{2} 가져옴 · 한국거래소$') {
    $problems += "둘째 줄은 '⏰ HH:MM 가져옴 · 한국거래소' 이어야 합니다."
}
foreach ($need in @('▪ KOSPI', '▪ KOSDAQ')) {
    if (-not ($lines | Where-Object { $_.Trim() -eq $need })) {
        $problems += "'$need' 줄이 없습니다."
    }
}
$changeLines = @($lines | Where-Object { $_.Trim() -match '^(▲|▼|-) [\d,]+(\.\d+)? \([+-]?\d+(\.\d+)?%\)$' })
if ($changeLines.Count -ne 2) {
    $problems += "전일 대비 줄이 2개('▲ 12.34 (+0.45%)' 모양)여야 합니다 (현재 $($changeLines.Count)개)."
}
if (-not ($lines | Where-Object { $_.Trim() -match '^📝 \S' })) {
    $problems += "'📝 한 줄 정리' 줄이 없습니다."
}
if ($lines[-1].Trim() -ne '※ 투자 추천 아님') {
    $problems += "마지막 줄은 '※ 투자 추천 아님' 이어야 합니다."
}

# 3) 투자 추천 금지어 (고지 문구는 빼고 검사)
$body = $text.Replace('※ 투자 추천 아님', '')
$banned = @('사라', '팔라', '사세요', '파세요', '매수하', '매도하', '매수 추천', '매도 추천',
            '추천합니다', '추천해요', '담으세요', '담아라', '손절', '익절', '목표가', '유망')
$hits = @($banned | Where-Object { $body.Contains($_) })
if ($hits.Count -gt 0) {
    $problems += "투자 추천으로 보이는 말이 있습니다: $($hits -join ', ')"
}

if ($problems.Count -gt 0) { Stop-Send $problems }
exit 0
