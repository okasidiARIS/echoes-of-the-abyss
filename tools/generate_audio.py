#!/usr/bin/env python3
"""
Procedural Dark-Fantasy Audio Generator for ECHOES OF THE ABYSS.
Synthesizes lightweight mono 16-bit 22050Hz WAV music loops, ambience, and SFX
using only Python's standard library for optimal Android APK size & zero licensing risk.
"""
import math
import os
import random
import struct
import wave

OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(__file__)), "assets", "audio")
os.makedirs(OUT_DIR, exist_ok=True)
SR = 22050


def save_wav(filename, samples):
    path = os.path.join(OUT_DIR, filename)
    with wave.open(path, "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        frames = bytearray()
        for s in samples:
            val = max(-1.0, min(1.0, s))
            frames.extend(struct.pack("<h", int(val * 32767)))
        wf.writeframes(bytes(frames))


def sine(freq, t):
    return math.sin(2.0 * math.pi * freq * t)


def tri(freq, t):
    p = (freq * t) % 1.0
    return 4.0 * abs(p - 0.5) - 1.0


def saw(freq, t):
    return 2.0 * ((freq * t) % 1.0) - 1.0


def gen_music_loop(filename, duration, root_hz, scale_ratios, bpm, mood="ambient"):
    n = int(SR * duration)
    samples = [0.0] * n
    beat_sec = 60.0 / bpm
    rng = random.Random(hash(filename) & 0xFFFF)

    # Smooth drone pad
    for i in range(n):
        t = i / SR
        fade = 1.0
        if t < 0.4:
            fade = t / 0.4
        elif t > duration - 0.4:
            fade = (duration - t) / 0.4
        lfo = 0.75 + 0.25 * sine(0.18, t)
        pad = (
            0.22 * sine(root_hz * 0.5, t)
            + 0.14 * sine(root_hz * scale_ratios[2] * 0.5, t)
            + 0.10 * tri(root_hz, t)
        ) * lfo
        if mood == "boss":
            pulse = 0.5 + 0.5 * sine(bpm / 60.0, t)
            pad += 0.16 * saw(root_hz * 0.5, t) * pulse * 0.5
        samples[i] = pad * fade

    # Melodic arpeggio / motifs
    step = 0
    pos = 0.0
    while pos < duration - beat_sec:
        ratio = scale_ratios[rng.randint(0, len(scale_ratios) - 1)]
        if mood == "boss":
            ratio = scale_ratios[[0, 3, 2, 4, 0, 5, 3, 1][step % 8] % len(scale_ratios)]
            note_len = beat_sec * 0.5
        else:
            note_len = beat_sec * rng.choice([1.0, 2.0])
        freq = root_hz * ratio * (2.0 if mood == "crystal" else 1.0)
        start = int(pos * SR)
        count = min(int(note_len * SR), n - start)
        for j in range(count):
            lt = j / SR
            env = math.exp(-lt * (3.5 if mood == "boss" else 1.8)) * min(1.0, lt / 0.02)
            tone = 0.20 * sine(freq, lt) + 0.08 * tri(freq * 2.0, lt)
            if mood == "cathedral":
                tone = 0.18 * sine(freq, lt) + 0.12 * sine(freq * 1.5, lt)
            samples[start + j] += tone * env
        pos += note_len
        step += 1

    # Soft limiter
    peak = max(abs(x) for x in samples) or 1.0
    scale = 0.72 / peak if peak > 0.72 else 1.0
    save_wav(filename, [x * scale for x in samples])


def gen_ambient_cave(filename, duration=6.0):
    n = int(SR * duration)
    rng = random.Random(42)
    samples = []
    lp = 0.0
    for i in range(n):
        t = i / SR
        noise = rng.uniform(-1.0, 1.0)
        lp = lp * 0.96 + noise * 0.04
        wind = lp * 0.45 * (0.6 + 0.4 * sine(0.15, t))
        rumble = 0.10 * sine(46.0, t)
        samples.append(wind + rumble)
    # Subtle water drips
    for dt in (1.1, 2.7, 4.4, 5.2):
        idx = int(dt * SR)
        for j in range(min(2200, n - idx)):
            lt = j / SR
            f = 980.0 + 420.0 * math.exp(-lt * 20.0)
            samples[idx + j] += 0.18 * sine(f, lt) * math.exp(-lt * 28.0)
    save_wav(filename, samples)


def gen_sfx_sweep(filename, f0, f1, dur, vol=0.5, wave_fn="sine", noise_amt=0.0):
    n = int(SR * dur)
    rng = random.Random(hash(filename) & 0xFFFF)
    samples = []
    phase = 0.0
    for i in range(n):
        t = i / SR
        u = t / dur
        freq = f0 + (f1 - f0) * u
        phase += freq / SR
        if wave_fn == "tri":
            w = 4.0 * abs((phase % 1.0) - 0.5) - 1.0
        elif wave_fn == "saw":
            w = 2.0 * (phase % 1.0) - 1.0
        else:
            w = math.sin(2.0 * math.pi * phase)
        if noise_amt > 0:
            w = w * (1.0 - noise_amt) + rng.uniform(-1.0, 1.0) * noise_amt
        env = (1.0 - u) ** 1.6 * min(1.0, t / 0.008)
        samples.append(w * env * vol)
    save_wav(filename, samples)


def gen_chime(filename, freqs, dur=0.7, vol=0.45):
    n = int(SR * dur)
    samples = [0.0] * n
    for idx, f in enumerate(freqs):
        start = int(idx * 0.07 * SR)
        for j in range(max(0, n - start)):
            lt = j / SR
            env = math.exp(-lt * 4.2) * min(1.0, lt / 0.01)
            samples[start + j] += (0.7 * sine(f, lt) + 0.3 * sine(f * 2.0, lt)) * env * vol / len(freqs) * 2.0
    save_wav(filename, samples)


def main():
    # Region & state music loops (short looping WAVs for compact APK)
    gen_music_loop("music_menu.wav", 8.0, 110.0, [1.0, 1.189, 1.335, 1.498, 1.782], 62, "ambient")
    gen_music_loop("music_forgotten.wav", 8.0, 110.0, [1.0, 1.122, 1.189, 1.498, 1.587], 68, "ambient")
    gen_music_loop("music_drowned.wav", 8.0, 98.0, [1.0, 1.189, 1.335, 1.498, 1.682], 64, "ambient")
    gen_music_loop("music_cathedral.wav", 8.0, 82.4, [1.0, 1.059, 1.335, 1.498, 1.587], 72, "cathedral")
    gen_music_loop("music_crystal.wav", 8.0, 146.8, [1.0, 1.189, 1.335, 1.498, 1.782], 84, "crystal")
    gen_music_loop("music_throne.wav", 8.0, 73.4, [1.0, 1.059, 1.189, 1.414, 1.498], 76, "cathedral")
    gen_music_loop("music_boss.wav", 6.0, 82.4, [1.0, 1.059, 1.189, 1.414, 1.498, 1.587], 132, "boss")
    gen_ambient_cave("ambient_cave.wav", 6.0)

    # SFX
    gen_sfx_sweep("sfx_jump.wav", 210, 460, 0.14, 0.42, "tri")
    gen_sfx_sweep("sfx_land.wav", 130, 52, 0.10, 0.45, "sine", 0.35)
    gen_sfx_sweep("sfx_attack.wav", 520, 140, 0.12, 0.45, "saw", 0.45)
    gen_sfx_sweep("sfx_hit.wav", 240, 78, 0.11, 0.55, "saw", 0.5)
    gen_sfx_sweep("sfx_hurt.wav", 190, 62, 0.24, 0.60, "saw", 0.5)
    gen_sfx_sweep("sfx_dash.wav", 420, 120, 0.18, 0.42, "tri", 0.6)
    gen_sfx_sweep("sfx_slam.wav", 180, 38, 0.32, 0.68, "saw", 0.55)
    gen_sfx_sweep("sfx_void_pulse.wav", 680, 260, 0.22, 0.48, "sine", 0.18)
    gen_sfx_sweep("sfx_death.wav", 260, 48, 0.65, 0.62, "saw", 0.35)
    gen_sfx_sweep("sfx_boss_roar.wav", 140, 46, 0.72, 0.68, "saw", 0.45)
    gen_sfx_sweep("sfx_ui_click.wav", 620, 420, 0.05, 0.28, "tri")
    gen_chime("sfx_checkpoint.wav", [293.7, 369.9, 440.0, 587.3], 0.85, 0.48)
    gen_chime("sfx_relic.wav", [440.0, 554.4, 659.3, 880.0], 0.75, 0.48)
    gen_chime("sfx_ability.wav", [261.6, 329.6, 392.0, 523.3, 659.3], 1.1, 0.55)
    print("Generated all WAV audio files in", OUT_DIR)


if __name__ == "__main__":
    main()
