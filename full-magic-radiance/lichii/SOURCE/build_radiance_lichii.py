"""Full Magic Radiance v1.0 corresponding patch source — GPL-3.0-or-later.

Standalone build wrapper for the existing accepted candidate-02 assembly.
The emitted IPS is byte-identical to the user-tested patch. No game data bundled.
Requires Python 3 and external keystone-engine 0.9.2 (not redistributed).
"""
from pathlib import Path
import argparse
import hashlib
import struct
from keystone import Ks, KS_ARCH_ARM64, KS_MODE_LITTLE_ENDIAN

BUILD_ID = 'E0F3CCFAF50065AE4EA01EB5AEB13B1A45DA3348'
TEXT_SHA256 = 'f71eb7b75b11dcc8d955f3f6e987a098573288d9ce41aa22a96272541e858c5f'
SITE, CAVE = 0x2cfe80, 0x3c463a0
SOURCE = '''
    ldr w8, [x19, #0x88]
    ldr w9, [x19, #0x90]
    cmp w9, #0
    b.le original
    cmp w8, w9
    b.eq allowed
original:
    tbnz w23, #0, skip
allowed:
    b #0x2cfe84
skip:
    b #0x2cfe8c
'''


def generate(text):
    if hashlib.sha256(text).hexdigest() != TEXT_SHA256:
        raise ValueError('Unsupported decoded main .text SHA-256')
    if text[SITE:SITE+4] != bytes.fromhex('77000037'):
        raise ValueError('Original hook signature mismatch')
    assembler = Ks(KS_ARCH_ARM64, KS_MODE_LITTLE_ENDIAN)
    condition = bytes(assembler.asm(SOURCE, CAVE)[0])
    jump = bytes(assembler.asm(f'b #{CAVE:#x}', SITE)[0])
    assert len(condition) == 36 and len(jump) == 4
    records = [(SITE, jump), (CAVE, condition)]
    return b'IPS32'+b''.join(struct.pack('>IH', a+0x100, len(d))+d for a,d in records)+b'EEOF'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--main-text', type=Path, required=True,
                        help='Decoded .text of your locally owned matching game main')
    parser.add_argument('--output', type=Path, default=Path('exefs')/(BUILD_ID+'.ips'))
    args = parser.parse_args()
    patch = generate(args.main_text.read_bytes())
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_bytes(patch)
    print(args.output, hashlib.sha256(patch).hexdigest())


if __name__ == '__main__':
    main()
