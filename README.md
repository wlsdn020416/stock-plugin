# stock-plugin

「오늘 증시 요약」이라고 말하면 한국거래소(KRX)에서 KOSPI·KOSDAQ 지수를 가져와 터미널에 정리해 보여 주고, 카카오톡 「나와의 채팅」으로도 보내는 Claude Code 플러그인입니다.

> 이 플러그인은 정보를 정리해 보여 줄 뿐 투자 추천을 하지 않습니다. 모든 투자 판단과 책임은 본인에게 있습니다.

## 준비물

- [Claude Code](https://code.claude.com)
- [Claude in Chrome](https://claude.com/chrome) 확장 프로그램: KRX 홈페이지를 열어 숫자를 읽는 데 씁니다. `www.krx.co.kr`, `index.krx.co.kr` 접근을 허용해 두세요.
- claude.ai에 연결한 PlayMCP 「카카오톡 나챗방」 커넥터: 카톡 전송에 씁니다. 이 플러그인에는 들어 있지 않으므로 claude.ai의 커넥터 설정에서 직접 연결하세요.
- Windows PowerShell: 카톡 전송 전 검사 훅이 PowerShell로 돌아갑니다.

## 설치

Claude Code 안에서 입력합니다.

```
/plugin marketplace add wlsdn020416/stock-plugin
/plugin install stock-plugin@stock-plugin
```

터미널(PowerShell)에서 한 프로젝트에만 설치하려면:

```powershell
claude plugin marketplace add wlsdn020416/stock-plugin --scope local
claude plugin install stock-plugin@stock-plugin --scope local
```

삭제:

```powershell
claude plugin uninstall stock-plugin@stock-plugin --scope local
claude plugin marketplace remove stock-plugin
```

## 사용법

Claude Code에 이렇게 말합니다.

```
오늘 증시 요약
```

또는 `/stock-plugin:market-summary` 로 직접 부를 수 있습니다.

카톡으로는 아래 모양으로 갑니다(200자 이내).

```
📈 오늘 증시 (12/18)
⏰ 12:47 가져옴 · 한국거래소

▪ KOSPI
5,169.00
▲ 15.34 (+0.30%)

▪ KOSDAQ
751.85
▲ 8.39 (+1.13%)

📝 장중 기준, 코스피·코스닥 모두 상승
※ 투자 추천 아님
```

위 숫자는 예시입니다. 실제로는 실행할 때 KRX에서 가져온 값이 들어갑니다.

## 구성

| 종류 | 파일 | 하는 일 |
| --- | --- | --- |
| 스킬 | `skills/market-summary/SKILL.md` | 전체 흐름: 데이터 가져오기, 양식 만들기, 터미널 출력, 카톡 전송 |
| 에이전트 | `agents/krx-fetcher.md` | Chrome으로 KRX 「주요지수」 페이지를 열어 숫자와 시각만 읽어 옴 |
| 훅 | `hooks/hooks.json`, `hooks/check-kakao.ps1` | 카톡 전송 직전에 양식, 200자, 투자 추천 금지어를 검사하고 어긋나면 막음 |

## 동작 원칙

- 숫자는 KRX 페이지에서 직접 읽은 값만 씁니다. 못 읽으면 카톡을 보내지 않습니다.
- 「가져온 시각」은 페이지를 읽은 이 PC의 시각입니다. KRX 기준 시각(20분 지연)은 터미널에 따로 보여 줍니다.
- 휴장일에는 직전 거래일 값을 보내며, 한 줄 정리에 그 사실을 적습니다.
- 「사라」, 「팔라」 같은 투자 추천은 하지 않으며, 훅이 한 번 더 막습니다.

## 라이선스

MIT
