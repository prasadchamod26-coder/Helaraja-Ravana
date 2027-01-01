# හෙළරජ රාවණා — Godot ව්‍යාපෘතිය

Godot 4.6 Stable හි `project.godot` විවෘත කර ධාවනය කරන්න (F5).

## අදියර 01 — රාවණාගේ උපත

ආරම්භක තිරය → උපත් කතාව සහ සිනමා දර්ශනය → තොටිල්ල වෙත ඇවිදීම → ළමා කාලය → නිදහසේ ගවේෂණය.

- පරිගණකය: WASD / ඊතල, ක්ලික් කර mouse එකෙන් බැලීම, Esc
- දුරකථනය: වම් පහළ joystick එක, තිරය අදිමින් බැලීම (සිරස් සහ තිරස් දෙකම)
- දුරකථනයේ සිංහල text-to-speech හඬක් ඇත්නම් "දෙබස අසන්න" බොත්තම පෙනේ

## ගොනු

| ගොනුව | කාර්යය |
|---|---|
| `scripts/main.gd` | කතාව, දෙබස්, අදියර ගලායාම |
| `scripts/world.gd` | පරිසරය, ආලෝක, චරිත, ගැටුම් හැඩ |
| `scripts/player.gd` | ඇවිදීම සහ කැමරාව |
| `scripts/hud.gd`, `scripts/joystick.gd` | තිර පාලක |
| `tests/smoke_test.gd` | ස්වයංක්‍රීය පරීක්ෂාව |

```
godot --headless --path web-game --fixed-fps 60 --script res://tests/smoke_test.gd
```

## තවම නැති දේ

අවසන් චරිත ආකෘති, අස්ථි සජීවීකරණ, පටිගත කළ හඬ සහ සංගීතය. ඒවා බලපත්‍ර පරීක්ෂා කර එක් කළ යුතුය.

Font: Noto Sans Sinhala (SIL Open Font License, `fonts/OFL.txt`).
