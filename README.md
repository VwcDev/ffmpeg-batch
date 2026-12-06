# ffmpeg-batch

Batch-convert a whole folder with ffmpeg: mp4, half size, under 10 MB for Discord, mp3, gif, 720p.

Runs ffmpeg over every video/audio file in a folder with presets that cover what people actually need. Output goes to `<folder>\converted`, originals are never touched.

## Usage

```
ffmpeg-batch mp4 "D:\Clips"        # anything -> H.264/AAC mp4
ffmpeg-batch small "D:\Clips"      # roughly half the size (CRF 28)
ffmpeg-batch discord "D:\Clips"    # fits under 10 MB, 2-pass
ffmpeg-batch mp3 "D:\Music videos"
ffmpeg-batch gif "D:\Clips"        # 480px, 12 fps
ffmpeg-batch 720p "D:\Clips"
```

## Notes

- Needs ffmpeg in PATH:  `winget install Gyan.FFmpeg`
- The discord preset calculates the bitrate from the clip length, so very long clips will look rough. Trim first.

## Install

Download `ffmpeg-batch.cmd` (or clone the repo) and run it from a terminal. Put it in a folder that is on your PATH to call it from anywhere. Windows 10 and 11, nothing else to install.

---

Part of a set of small Windows tools. More on [my profile](https://github.com/VwcDev). MIT licensed.
