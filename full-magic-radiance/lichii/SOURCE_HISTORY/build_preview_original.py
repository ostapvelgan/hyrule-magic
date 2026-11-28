"""Candidate 02: admit full meters to native BeforeMpUseIn visual path.

Candidate 01 remains preserved and failed the user's requested visual test.
No native skill/gameplay event is simulated.
"""
from pathlib import Path
import json, struct, sys, zipfile
sys.dont_write_bytecode=True
ROOT=Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT.parent/'Tunic Ports Codex'))
import build_tunic_ports as B
MOD='Full Magic Glow - Skill Highlight TEST v0.2'
ZIP=ROOT/'dist/Full Magic Glow v0.2 Skill Highlight TEST (Lichii).zip'
SITE,CAVE=0x2cfe80,0x3c463a0
SIGNATURE=bytes.fromhex('77000037')
SOURCE='''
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
README='''Full Magic Glow - SKILL HIGHLIGHT TEST v0.2 / PERSONAL USE
Candidate full-magic-preview-02. Lichii 177; title 0400486024DEC000;
update 131072, main E0F3CCFAF50065AE4EA01EB5AEB13B1A45DA3348.
EXPERIMENTAL: rendering and gameplay not yet verified.

Replaces failed candidate 01, which kept GlowLoop active but did not show the
requested skill-button highlight. Enable ONLY ONE Full Magic Glow candidate.
This version admits a full positive Magic Meter to the native BeforeMpUseIn
highlight path. The existing code starts that visual when at frame zero, keeps
it displayed, and naturally drives GlowLoop when the highlight is visible.
Below full, the original native eligibility and reverse/fade-out logic resume.
This does not simulate pressing a skill button or send a spell/refill event.
Normal magic-skill preview visuals can still appear below full as in the game.

One 4-byte native visual-branch hook and a 36-byte condition. No module/subsdk,
RomFS/layout replacement, save edit, magic-value change, sound hook or grant.
Reads current and maximum; supports any positive capacity without hardcoding.
Original HUD visibility and Lens/skill-preview inputs remain native.
Infinite Magic is optional. Consumption cannot be checked while that mod keeps
the meter full; test consumption in a separate run with it disabled.

INSTALL: save and fully close Lichii. Disable Full Magic Glow v1.0 TEST (candidate
01) and any other glow candidate. Import this ZIP; enable
Full Magic Glow - Skill Highlight TEST v0.2. Keep other working mods unchanged.
REMOVE: fully close Lichii and disable/remove only this test.

FOCUSED TEST:
1. Load a test save with a full Magic Meter and do NOT press a skill button.
   Compare with the highlight seen when starting a magic skill: bright green
   outer glow and sparkles. Wait 30 seconds: stable effect, no sound/message spam.
2. Spend magic: the persistent highlight should fade away using the game's
   native animation. Refill to full: it should return. Verify unchanged costs.
3. Test normal/upgraded meter capacities, empty meter, partial pickups and reload.
4. Check pause/menu, dialogue, cutscene, scene change and spell cancellation.
   No extra HUD visibility and no stale glow when returning with partial magic.
5. Check normal skill preview below full and Lens behavior against baseline.
6. Test with Infinite Magic both disabled and enabled in separate launches.
Report whether it boots, whether the exact desired highlight appears at idle
full MP, whether it clears below full, and which magic/suite mods were enabled.

Static and CPU tests verify branching only; they do not certify appearance,
audio, game state, renderer behavior or gameplay. Build 341 and native
Longshot/Hookshot are unverified. Do not install Switch IPS in a native rebuild.
'''

def records():
    assert B.sha(B.TEXT)=='f71eb7b75b11dcc8d955f3f6e987a098573288d9ce41aa22a96272541e858c5f'
    assert B.TEXT[SITE:SITE+4]==SIGNATURE
    code=B.asm(SOURCE,CAVE)
    assert len(code)==36 and 0x3c46394<=CAVE<CAVE+len(code)<=0x3c46400
    return [(SITE,B.asm(f'b #{CAVE:#x}',SITE)),(CAVE,code)]

def main():
    recs=records()
    data=b'IPS32'+b''.join(struct.pack('>IH',a+0x100,len(d))+d for a,d in recs)+b'EEOF'
    files={f'exefs/{B.BUILD_ID}.ips':data,'README.txt':README.encode()}
    ZIP.parent.mkdir(exist_ok=True)
    for rel,d in files.items():
        p=ROOT/'out/preview-02'/MOD/rel;p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(d)
    with zipfile.ZipFile(ZIP,'w',zipfile.ZIP_DEFLATED) as z:
        for rel,d in sorted(files.items()):
            info=zipfile.ZipInfo(f'{B.TITLE}/{MOD}/{rel}',(2026,11,21,0,0,0));info.external_attr=0o644<<16
            z.writestr(info,d,compress_type=zipfile.ZIP_DEFLATED)
    manifest={'candidate':'full-magic-preview-02','title':B.TITLE,'build_id':B.BUILD_ID,
              'target':'Lichii 177/update 131072','zip':str(ZIP),'sha256':B.sha(ZIP.read_bytes()),
              'patches':[{'address':hex(a),'size':len(d),'bytes':d.hex()} for a,d in recs],
              'files':{n:{'size':len(d),'sha256':B.sha(d)} for n,d in files.items()},
              'runtime_dependencies':[],'romfs':[],'subsdk':[],
              'prior_candidate':'full-magic-glow-01: user reported desired glow did not work; disable it',
              'gameplay':'UNTESTED'}
    (ROOT/'out/preview-02/manifest.json').write_text(json.dumps(manifest,indent=2),encoding='utf8')
    print('Built',ZIP)

if __name__=='__main__':main()
