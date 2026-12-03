
# /// script
# requires-python = "==3.13.*"
# dependencies = []
# ///
"""Generate procedural sound effects for the stretchy dachshund game."""

import math
import struct
import wave
from pathlib import Path

SAMPLE_RATE = 44100
OUTPUT_DIR = Path(__file__).resolve().parent.parent / "sfx"


def make_tone(
    start_freq: float,
    end_freq: float,
    duration: float,
    volume: float = 0.3,
) -> list[float]:
    """Generate a sine-wave tone with a smooth attack and release."""
    sample_count = int(SAMPLE_RATE * duration)
    samples = []

    for i in range(sample_count):
        t = i / SAMPLE_RATE
        progress = i / max(sample_count - 1, 1)
        frequency = start_freq + (end_freq - start_freq) * progress

        phase = 2.0 * math.pi * (
            start_freq * t
            + (end_freq - start_freq) * t * progress / 2.0
        )

        envelope = min(1.0, i / (SAMPLE_RATE * 0.015))
        envelope *= min(1.0, (sample_count - i) / (SAMPLE_RATE * 0.04))

        fundamental = math.sin(phase)
        harmonic = 0.2 * math.sin(phase * 2.0)

        samples.append(volume * envelope * (fundamental + harmonic))

    return samples


def make_sequence(notes: list[tuple[float, float, float]]) -> list[float]:
    """Join several tones with short gaps."""
    result = []

    for start, end, duration in notes:
        result.extend(make_tone(start, end, duration))
        result.extend([0.0] * int(SAMPLE_RATE * 0.025))

    return result


def write_wav(filename: str, samples: list[float]) -> None:
    """Write normalized samples as a 16-bit mono WAV file."""
    path = OUTPUT_DIR / filename

    pcm = bytearray()
    for sample in samples:
        value = max(-1.0, min(1.0, sample))
        pcm.extend(struct.pack("<h", int(value * 32767)))

    with wave.open(str(path), "wb") as output:
        output.setnchannels(1)
        output.setsampwidth(2)
        output.setframerate(SAMPLE_RATE)
        output.writeframes(pcm)

    print(f"Generated {path}")


def main() -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    # Turning: a quick, light upward chirp, shorter than a movement tick.
    write_wav("turn.wav", make_tone(480, 720, 0.07, volume=0.22))

    # Fetching a bone: two bright ascending notes.
    write_wav(
        "eat.wav",
        make_sequence([
            (660, 880, 0.09),
            (880, 1100, 0.12),
        ]),
    )

    # Crashing: a low descending sound.
    write_wav(
        "crash.wav",
        make_sequence([
            (220, 110, 0.30),
            (110, 65, 0.25),
        ]),
    )

    # Starting: a short three-note ascending arpeggio.
    write_wav(
        "start.wav",
        make_sequence([
            (440, 440, 0.10),
            (554.37, 554.37, 0.10),
            (659.25, 659.25, 0.16),
        ]),
    )


if __name__ == "__main__":
    main()
