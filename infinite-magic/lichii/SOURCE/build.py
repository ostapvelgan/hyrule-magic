"""GPL-3.0-only. Build the fully sourced replacement; never edits an installation.

NSO/ELF wrapping adapted from Wayfarer's documented freestanding build layout.
No game bytes are required to compile this module. A separate signature/conflict
audit against the exact local game is required before packaging a test build.
"""
from pathlib import Path
import argparse
import hashlib
import json
import shutil
import struct
import subprocess

ROOT = Path(__file__).resolve().parent
BUILD_ID = 'E0F3CCFAF50065AE4EA01EB5AEB13B1A45DA3348'
SITE, CAVE, BRIDGE = 0x49d8c0, 0x3c46bc0, 0x4e9f900


def sha(data):
    return hashlib.sha256(data).hexdigest()


def elf_sections(data):
    assert data[:4] == b'\x7fELF' and data[4:6] == b'\x02\x01'
    off = struct.unpack_from('<Q', data, 0x28)[0]
    stride, count, names = struct.unpack_from('<HHH', data, 0x3a)
    sections = [struct.unpack_from('<IIQQQQIIQQ',data,off+i*stride) for i in range(count)]
    name_data = data[sections[names][4]:sections[names][4]+sections[names][5]]
    def name(n): return name_data[n:name_data.index(b'\0',n)].decode()
    return sections, {name(s[0]):s for s in sections}


def symbols(data, sections):
    result = {}
    for s in sections:
        if s[1] != 2: continue
        strings = sections[s[6]]
        blob = data[strings[4]:strings[4]+strings[5]]
        for at in range(s[4],s[4]+s[5],s[9]):
            n,info,other,index,value,size = struct.unpack_from('<IBBHQQ',data,at)
            if n and index:
                label = blob[n:blob.index(b'\0',n)].decode()
                result[label] = {'address':value,'size':size}
    return result


def branch(pc,target):
    delta = target-pc
    assert delta % 4 == 0 and -(1<<27) <= delta < 1<<27
    return struct.pack('<I',0x14000000 | ((delta>>2)&0x3ffffff))


def ips():
    page_delta = ((BRIDGE&~0xfff)-(CAVE&~0xfff))>>12
    adrp = 0x90000010 | ((page_delta&3)<<29) | (((page_delta>>2)&0x7ffff)<<5)
    ldr = 0xf9400000 | (((BRIDGE&0xfff)//8)<<10) | (16<<5) | 16
    stub = struct.pack('<IIII',adrp,ldr,0xb4000050,0xd61f0200)
    stub += struct.pack('<I',0xd503237f)+branch(CAVE+20,SITE+4)
    records=[(SITE,branch(SITE,CAVE)),(CAVE,stub)]
    return b'IPS32'+b''.join(struct.pack('>IH',a+0x100,len(d))+d for a,d in records)+b'EEOF'


def build(clang,lld,out):
    out.mkdir(parents=True,exist_ok=True)
    flags=['--target=aarch64-none-elf','-mcpu=cortex-a57','-O2','-ffreestanding',
           '-fno-builtin','-fno-stack-protector','-fno-pic','-fno-pie',
           '-fno-unwind-tables','-fno-asynchronous-unwind-tables','-Wall','-Wextra','-Werror']
    commands=[]
    for src,obj in [('src/infinite_magic.c','infinite_magic.o'),('src/module.S','module.o')]:
        command=[str(clang),*flags,'-c',str(ROOT/src),'-o',str(out/obj)]
        subprocess.run(command,check=True);commands.append(command)
    command=[str(lld),'-T',str(ROOT/'src/link.ld'),'--build-id=none','--no-undefined',
             '-o',str(out/'infinite_magic.elf'),str(out/'module.o'),str(out/'infinite_magic.o')]
    subprocess.run(command,check=True);commands.append(command)
    elf=(out/'infinite_magic.elf').read_bytes()
    raw,sec=elf_sections(elf)
    assert not any(s[1] in (4,9) and s[5] for s in raw), 'Unexpected runtime relocation'
    payload=[]
    for name in ['.text','.rodata','.data']:
        s=sec[name];payload.append((s[3],elf[s[4]:s[4]+s[5]]))
    assert payload[0][0]==0 and all(a%0x1000==0 for a,d in payload)
    bss_end=sec['.bss'][3]+sec['.bss'][5]
    bss_size=bss_end-(payload[2][0]+len(payload[2][1]))
    header=bytearray(0x100);header[:4]=b'NSO0';struct.pack_into('<I',header,12,0x38)
    offset=0x100
    for i,(address,data) in enumerate(payload):
        struct.pack_into('<III',header,0x10+0x10*i,offset,address,len(data))
        struct.pack_into('<I',header,0x60+4*i,len(data))
        header[0xa0+32*i:0xc0+32*i]=hashlib.sha256(data).digest()
        offset+=len(data)
    struct.pack_into('<I',header,0x3c,bss_size)
    header[0x40:0x60]=hashlib.sha256(b''.join(d for a,d in payload)).digest()
    module=bytes(header)+b''.join(d for a,d in payload)
    exefs=out/'exefs';exefs.mkdir(exist_ok=True)
    (exefs/'subsdk3').write_bytes(module)
    (exefs/(BUILD_ID+'.ips')).write_bytes(ips())
    record={'candidate':'lichii-sourced-replacement-01','original_source_recovered':False,
            'gameplay':'NOT TESTED','main_build':BUILD_ID,
            'module_sha256':sha(module),'ips_sha256':sha(ips()),
            'bss_size':bss_size,'segments':[{'va':a,'size':len(d)} for a,d in payload],
            'symbols':symbols(elf,raw),
            'sources':{str(p.relative_to(ROOT)):sha(p.read_bytes()) for p in [ROOT/'build.py',*sorted((ROOT/'src').glob('*'))]},
            'clang_version':subprocess.check_output([str(clang),'--version'],text=True).splitlines()[0],
            'lld_version':subprocess.check_output([str(lld),'--version'],text=True).splitlines()[0],
            'commands':commands}
    (out/'build-manifest.json').write_text(json.dumps(record,indent=2))
    print('Built sourced replacement:',exefs)
    print('Module',record['module_sha256'],'IPS',record['ips_sha256'])


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--clang',default=shutil.which('clang'))
    p.add_argument('--lld',default=shutil.which('ld.lld'))
    p.add_argument('--out',type=Path,default=ROOT/'out/build')
    args=p.parse_args()
    if not args.clang or not args.lld:p.error('Provide --clang and --lld paths to an AArch64-capable LLVM toolchain')
    build(args.clang,args.lld,args.out.resolve())


if __name__=='__main__':main()
