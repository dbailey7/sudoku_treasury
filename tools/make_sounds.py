"""
Generates success6.wav through success10.wav — cheery/uplifting victory sounds
for David's Sudoku Treasury.

All sounds are synthesized from sine waves (no external libraries required).
Run from any directory; output goes to assets/sounds/ relative to this script.
"""

import wave, struct, math, os

SAMPLE_RATE = 44100
CHANNELS    = 1
SAMPWIDTH   = 2          # 16-bit
MAX_AMP     = 32000

def write_wav(path: str, frames: list[float]):
    samples = [max(-MAX_AMP, min(MAX_AMP, int(f * MAX_AMP))) for f in frames]
    with wave.open(path, 'w') as wf:
        wf.setnchannels(CHANNELS)
        wf.setsampwidth(SAMPWIDTH)
        wf.setframerate(SAMPLE_RATE)
        wf.writeframes(struct.pack(f'<{len(samples)}h', *samples))
    print(f'  Wrote {path}  ({len(frames)/SAMPLE_RATE:.2f}s)')

def note(freq: float, duration: float, amp: float = 0.9,
         attack: float = 0.02, decay: float = 0.05,
         sustain: float = 0.75, release: float = 0.15,
         harmonics: list[tuple[float,float]] | None = None) -> list[float]:
    """Synthesise a single note with ADSR envelope and optional harmonics."""
    n      = int(duration * SAMPLE_RATE)
    attack_n  = int(attack  * SAMPLE_RATE)
    decay_n   = int(decay   * SAMPLE_RATE)
    release_n = int(release * SAMPLE_RATE)
    sustain_n = max(0, n - attack_n - decay_n - release_n)

    if harmonics is None:
        harmonics = [(1.0, 1.0), (2.0, 0.4), (3.0, 0.15), (4.0, 0.05)]

    frames = []
    for i in range(n):
        t = i / SAMPLE_RATE
        # envelope
        if i < attack_n:
            env = i / attack_n
        elif i < attack_n + decay_n:
            env = 1.0 - (1.0 - sustain) * (i - attack_n) / decay_n
        elif i < attack_n + decay_n + sustain_n:
            env = sustain
        else:
            rem = i - attack_n - decay_n - sustain_n
            env = sustain * (1.0 - rem / release_n)
        # waveform
        sample = 0.0
        for (mult, rel_amp) in harmonics:
            sample += rel_amp * math.sin(2 * math.pi * freq * mult * t)
        total = sum(a for _, a in harmonics)
        frames.append(amp * env * sample / total)
    return frames

def silence(duration: float) -> list[float]:
    return [0.0] * int(duration * SAMPLE_RATE)

def mix(*tracks: list[float]) -> list[float]:
    """Mix multiple tracks together (normalised so they don't clip)."""
    length = max(len(t) for t in tracks)
    out = [0.0] * length
    for track in tracks:
        for i, s in enumerate(track):
            out[i] += s
    peak = max(abs(s) for s in out) or 1.0
    return [s / peak for s in out]

def concat(*parts: list[float]) -> list[float]:
    out = []
    for p in parts:
        out.extend(p)
    return out

# ── note frequency helpers ───────────────────────────────────────────────────
def freq(note_name: str, octave: int) -> float:
    """Return frequency in Hz for a note name + octave (e.g. 'C', 4)."""
    semitones = {'C':0,'C#':1,'Db':1,'D':2,'D#':3,'Eb':3,'E':4,
                 'F':5,'F#':6,'Gb':6,'G':7,'G#':8,'Ab':8,'A':9,
                 'A#':10,'Bb':10,'B':11}
    half = semitones[note_name] + (octave + 1) * 12
    return 440.0 * (2 ** ((half - 69) / 12))

# ── bell-like harmonic mix ───────────────────────────────────────────────────
BELL = [(1.0,1.0),(2.0,0.3),(3.0,0.2),(4.2,0.1),(5.4,0.05)]
BRIGHT = [(1.0,1.0),(2.0,0.5),(3.0,0.25),(4.0,0.1)]

# ════════════════════════════════════════════════════════════════════════════
# success6 — Cheerful three-note ascending arpeggio (C major: C-E-G)
# Light, bright, celebratory
# ════════════════════════════════════════════════════════════════════════════
def make_success6() -> list[float]:
    c = note(freq('C', 5), 0.22, harmonics=BELL)
    e = note(freq('E', 5), 0.22, harmonics=BELL)
    g = note(freq('G', 5), 0.40, harmonics=BELL, release=0.25)
    return concat(c, silence(0.04), e, silence(0.04), g)

# ════════════════════════════════════════════════════════════════════════════
# success7 — Playful ascending 5-note scale run (C D E G C)
# Quick and bouncy
# ════════════════════════════════════════════════════════════════════════════
def make_success7() -> list[float]:
    notes = [
        note(freq('C', 4), 0.14, attack=0.01, decay=0.03, release=0.08),
        note(freq('D', 4), 0.14, attack=0.01, decay=0.03, release=0.08),
        note(freq('E', 4), 0.14, attack=0.01, decay=0.03, release=0.08),
        note(freq('G', 4), 0.14, attack=0.01, decay=0.03, release=0.08),
        note(freq('C', 5), 0.35, attack=0.01, decay=0.05, release=0.20),
    ]
    out = []
    for n in notes:
        out.extend(n)
        out.extend(silence(0.02))
    return out

# ════════════════════════════════════════════════════════════════════════════
# success8 — Warm "ta-daaa!" two-chord fanfare (G then C, major)
# Short but triumphant
# ════════════════════════════════════════════════════════════════════════════
def make_success8() -> list[float]:
    chord_g = mix(
        note(freq('G', 4), 0.18, amp=0.7, harmonics=BRIGHT),
        note(freq('B', 4), 0.18, amp=0.6, harmonics=BRIGHT),
        note(freq('D', 5), 0.18, amp=0.5, harmonics=BRIGHT),
    )
    chord_c = mix(
        note(freq('C', 4), 0.45, amp=0.7, harmonics=BRIGHT, release=0.28),
        note(freq('E', 4), 0.45, amp=0.6, harmonics=BRIGHT, release=0.28),
        note(freq('G', 4), 0.45, amp=0.5, harmonics=BRIGHT, release=0.28),
        note(freq('C', 5), 0.45, amp=0.4, harmonics=BRIGHT, release=0.28),
    )
    return concat(chord_g, silence(0.06), chord_c)

# ════════════════════════════════════════════════════════════════════════════
# success9 — Three bright chime strikes, slightly rising pitch
# Delicate and sparkling
# ════════════════════════════════════════════════════════════════════════════
def make_success9() -> list[float]:
    c1 = note(freq('E', 5), 0.45, amp=0.8, attack=0.005, decay=0.04,
              sustain=0.3, release=0.35, harmonics=BELL)
    c2 = note(freq('G', 5), 0.45, amp=0.8, attack=0.005, decay=0.04,
              sustain=0.3, release=0.35, harmonics=BELL)
    c3 = note(freq('C', 6), 0.60, amp=0.8, attack=0.005, decay=0.04,
              sustain=0.2, release=0.50, harmonics=BELL)
    return concat(c1, silence(0.08), c2, silence(0.08), c3)

# ════════════════════════════════════════════════════════════════════════════
# success10 — Happy little "win jingle": C-E-G-C arpeggio then full chord
# Warm and satisfying
# ════════════════════════════════════════════════════════════════════════════
def make_success10() -> list[float]:
    arp = concat(
        note(freq('C', 4), 0.13, attack=0.01, decay=0.02, release=0.07),
        silence(0.02),
        note(freq('E', 4), 0.13, attack=0.01, decay=0.02, release=0.07),
        silence(0.02),
        note(freq('G', 4), 0.13, attack=0.01, decay=0.02, release=0.07),
        silence(0.02),
        note(freq('C', 5), 0.13, attack=0.01, decay=0.02, release=0.07),
        silence(0.04),
    )
    chord = mix(
        note(freq('C', 4), 0.55, amp=0.7, attack=0.02, release=0.30),
        note(freq('E', 4), 0.55, amp=0.6, attack=0.02, release=0.30),
        note(freq('G', 4), 0.55, amp=0.5, attack=0.02, release=0.30),
        note(freq('C', 5), 0.55, amp=0.45, attack=0.02, release=0.30),
    )
    return concat(arp, chord)

# ── main ─────────────────────────────────────────────────────────────────────
def main():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    sounds_dir = os.path.join(os.path.dirname(script_dir), 'assets', 'sounds')
    os.makedirs(sounds_dir, exist_ok=True)

    generators = {
        'success6':  make_success6,
        'success7':  make_success7,
        'success8':  make_success8,
        'success9':  make_success9,
        'success10': make_success10,
    }

    print('Generating cheery success sounds...')
    for name, fn in generators.items():
        frames = fn()
        path = os.path.join(sounds_dir, f'{name}.wav')
        write_wav(path, frames)
    print('Done!')

if __name__ == '__main__':
    main()
