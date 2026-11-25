from pathlib import Path
from fontTools import subset

project_dir = Path(__file__).resolve().parent.parent
output_dir = project_dir / ".build/resources/Fonts"
output_dir.mkdir(parents=True, exist_ok=True)

# LockscreenTimeFormatter: time, MM.dd, English or Simplified Chinese EEE / a.
characters = {
    "Smartisan_Latin-Bold": "0123456789",
    "Smartisan_Compact-Regular-680": "0123456789. AMPM SunMonTueWedThuFriSat周日一二三四五六上午下",
    "SmartisanClock-Light": "0123456789:AMP",
    "Smartisan_Compact-Regular": "0123456789:. AMPM SunMonTueWedThuFriSat周日一二三四五六上午下",
    "Smartisan_Compact-Bold": "0123456789. AMPM SunMonTueWedThuFriSat周日一二三四五六上午下",
}

for name, text in characters.items():
    filename = f"{name}.otf"
    subset.main([
        str(project_dir / "Resources/Fonts" / filename),
        f"--text={text}",
        f"--output-file={output_dir / filename}",
        "--layout-features=*",
        "--name-IDs=*",
        "--name-languages=*",
        "--no-ignore-missing-unicodes",
    ])
