# sox

SoX (Sound eXchange): audio conversion, editing and effects from the command line.

Format follows the file extension: `sox input output [effects]`.

## Show file info

```bash
soxi input.wav
```

## Convert

```bash
sox input.wav output.flac
sox input.wav -C 192 output.mp3     # -C: MP3 bitrate in kbps
```

## Change sample rate, channels, bit depth

```bash
sox input.wav -r 16000 -c 1 -b 16 output.wav   # 16 kHz mono, common for speech-to-text
```

## Trim

```bash
sox input.wav output.wav trim 10 20     # start at 10s, keep 20s
sox input.wav output.wav trim 10 =30    # from 10s to 30s
```

## Join files

```bash
sox part1.wav part2.wav output.wav   # same sample rate and channel count
```

## Volume

```bash
sox input.wav output.wav gain -n -1     # normalize peak to -1 dB
sox input.wav output.wav vol 0.5        # half amplitude
```

## Fade, speed, silence

```bash
sox input.wav output.wav fade t 2 -0 3          # 2s fade in, 3s fade out
sox input.wav output.wav tempo 1.25             # faster, same pitch
sox input.wav output.wav silence 1 0.1 1% reverse silence 1 0.1 1% reverse   # cut silence at both ends
```

## Remove constant background noise

```bash
sox input.wav -n trim 0 0.5 noiseprof noise.prof    # first 0.5s must be noise only
sox input.wav output.wav noisered noise.prof 0.21
```

## Record and play

```bash
rec output.wav          # Ctrl+C to stop; the terminal needs microphone permission
play input.wav
```

## Notes

- No AAC/M4A support, and no video files. Extract the audio with [ffmpeg.md](ffmpeg.md) first.
- Full stats (peak, RMS level): `sox input.wav -n stats`
- SoX overwrites the output without asking. Add `--no-clobber` to get a prompt.
