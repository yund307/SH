# SO-101 Windows 설치

Windows x64에서 이 폴더를 열고 PowerShell로 다음 명령을 실행하세요. Google Drive를 사용한다면 스크립트를 먼저 동기화하세요.

```powershell
.\setup-so101.ps1
```

Python 3.12 x64를 찾지 못하면 WinGet으로 설치를 시도합니다. 가상환경은 동기화 폴더 밖의 기본 사용자 경로 `$HOME\SO101\.venv-061`에 만들거나 기존 환경을 재사용합니다. LeRobot 0.6.1과 core_scripts, feetech를 설치하고 의존성 및 모듈 로딩을 검사합니다.

마지막에 Setup OK가 표시되면 설치 검사를 통과한 것입니다. COM 포트가 0개여도 설치는 성공할 수 있습니다. 다음 명령으로 포트 목록을 다시 확인할 수 있습니다.

```powershell
& "$HOME\SO101\.venv-061\Scripts\python.exe" -m serial.tools.list_ports -v
```

이 과정은 모터에 명령을 보내지 않습니다.
