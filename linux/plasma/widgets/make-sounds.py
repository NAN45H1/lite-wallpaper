#!/usr/bin/env python3
"""Makes the sounds of the soundscape widget from noise. Needs numpy and ffmpeg."""
import pathlib, subprocess
import numpy as np

RATE, LONG = 32000, 45
N = RATE * LONG
OUT = pathlib.Path(__file__).parent / "litewidgets/contents/sounds"
rng = np.random.default_rng(7)
t = np.arange(N) / RATE

def noise(shape):
    """Noise with a loudness for each frequency. It is made of whole waves, so its end fits its beginning."""
    f = np.fft.rfftfreq(N, 1 / RATE)
    x = np.fft.irfft(shape(np.maximum(f, 1)) * np.exp(2j * np.pi * rng.random(f.size)), N)
    return x / x.std()

def band(low, high): return lambda f: 1 / np.sqrt(f) / (1 + (low / f) ** 4) / (1 + (f / high) ** 4)
def slow(*turns):
    """Something that comes and goes, 0 to 1, a whole number of times"""
    x = sum(np.sin(2 * np.pi * (n * t / LONG + rng.random())) for n in turns)
    return (x - x.min()) / (x.max() - x.min())

def rain():
    x = noise(band(500, 9000)) * 0.5 + noise(band(90, 500)) * 0.25
    drops = np.zeros(N)
    for _ in range(LONG * 45):
        at, n, f = rng.integers(N), 700, rng.uniform(1400, 5200)
        drops[(at + np.arange(n)) % N] += rng.random() ** 3 * np.sin(2 * np.pi * f * np.arange(n) / RATE) * np.exp(-np.arange(n) / 90)
    return x + drops * 1.6

def wind():
    a, b = slow(2, 5, 9), slow(3, 4, 11)
    return noise(band(60, 260)) * (0.35 + a) + noise(band(300, 700)) * 0.55 * a ** 2 + noise(band(900, 2600)) * 0.16 * b ** 2

def waves():
    turn = 5 * t / LONG % 1
    swell = np.where(turn < 0.35, (turn / 0.35) ** 2, np.exp(-(turn - 0.35) * 4.5)) * (0.75 + 0.25 * slow(1, 2))
    return noise(band(50, 400)) * (0.3 + 0.5 * swell) + noise(band(400, 6000)) * 0.9 * swell

def meadow():
    x = noise(band(150, 900)) * 0.22 * (0.4 + slow(2, 5)) + noise(band(2000, 6000)) * 0.05 * slow(3, 7)
    for f, every, loud in ((4300, 0.9, 0.2), (4750, 1.25, 0.13), (3900, 1.5, 0.1)):
        turn = t / LONG * round(LONG / every) % 1 * every
        chirp = np.clip(np.sin(2 * np.pi * 26 * turn), 0, 1) ** 2 * (turn < 0.23)
        x = x + loud * chirp * np.sin(2 * np.pi * f * t) * (0.5 + 0.5 * slow(2, 3))
    return x

OUT.mkdir(exist_ok=True)
for make in (rain, wind, waves, meadow):
    x = np.stack([make(), make()], 1)       # Left and right are not the same
    if make in (waves, meadow): x = x * 0.6 + x[:, ::-1] * 0.4
    x = (x / np.abs(x).max() * 0.8 * 32767).astype("<i2")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(RATE), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "2", "-map_metadata", "-1", "-fflags", "+bitexact", str(OUT / (make.__name__ + ".ogg"))], input=x.tobytes(), check=True)
