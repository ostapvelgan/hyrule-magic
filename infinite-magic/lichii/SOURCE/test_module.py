"""GPL-3.0-only. ARM64 CPU tests with modeled game APIs; not gameplay validation.

Optionally compares observable calls with the prior working NSO from a ZIP.
Unicorn executes our mod code only. No game executable is run.
"""
from pathlib import Path
import argparse
import hashlib
import json
import struct
import sys
import zipfile

ROOT=Path(__file__).resolve().parent
MAIN, MOD, POOL, STACK, STOP = 0x10000000,0x70000000,0x30000000,0x50000000,0x60000000
TITLE=0x0400486024dec000
NATIVE={0xbcc100:'event',0x20fd90:'loading',0x17b3b0:'get',0x9b39e0:'set',0x944e50:'component',0x2e80f80:'fill'}


def load_nso(data):
    assert data[:4]==b'NSO0' and struct.unpack_from('<I',data,12)[0]&7==0
    segments=[]
    for i in range(3):
        off,va,size=struct.unpack_from('<III',data,16+16*i)
        payload=data[off:off+size]
        assert hashlib.sha256(payload).digest()==data[0xa0+32*i:0xc0+32*i]
        segments.append((va,payload))
    mod0=struct.unpack_from('<I',segments[0][1],4)[0]
    data_va,payload=segments[2]
    at=mod0-data_va
    assert payload[at:at+4]==b'MOD0'
    dyn,bss_start,bss_end,eh0,eh1,obj=struct.unpack_from('<6I',payload,at+4)
    assert mod0+bss_start<=mod0+obj and mod0+obj+0x400<=mod0+bss_end
    assert data_va+len(payload)+struct.unpack_from('<I',data,0x3c)[0]>=mod0+bss_end
    tags={}
    cursor=at+dyn
    while True:
        tag,value=struct.unpack_from('<QQ',payload,cursor);cursor+=16
        if not tag:break
        tags[tag]=value
    assert tags[8]==0 and tags[9]==24 and tags[11]==24 and tags[10]==4
    assert 0<tags[12]<len(segments[0][1])
    return segments,tags[12]


class World:
    def __init__(self,segments,offsets,options):
        from unicorn import Uc,UC_ARCH_ARM64,UC_MODE_ARM,UC_HOOK_CODE,UC_HOOK_INTR
        from unicorn.arm64_const import UC_ARM64_REG_X0,UC_ARM64_REG_X30,UC_ARM64_REG_PC,UC_ARM64_REG_SP
        self.X0,self.LR,self.PC,self.SP=UC_ARM64_REG_X0,UC_ARM64_REG_X30,UC_ARM64_REG_PC,UC_ARM64_REG_SP
        self.c=Uc(UC_ARCH_ARM64,UC_MODE_ARM);self.options=options;self.calls=[];self.logs=[];self.offsets=offsets
        self.maximum=options.get('maximum',96);self.current=options.get('current',12)
        pages={MAIN,MAIN+0x4c7e000,MAIN+0x4e78000,MAIN+0x4e9f000,MAIN+0x3c46000,STOP}
        pages.update((MAIN+n)&~0xfff for n in NATIVE)
        for page in pages:self.c.mem_map(page,0x1000)
        self.c.mem_map(MOD,0x10000);self.c.mem_map(POOL,0x20000);self.c.mem_map(STACK,0x10000)
        for address,payload in segments:self.c.mem_write(MOD+address,payload)
        self.c.mem_write(MAIN+4,struct.pack('<I',0 if options.get('wrong_fingerprint') else 0x3c4705c))
        self.update,self.actor,self.db,self.state,self.resource,self.magic = [POOL+x for x in (0x100,0x1000,0x3000,0x8000,0xb000,0x10000)]
        self.gd,self.ev,self.pouch=POOL+0x16000,POOL+0x16200,POOL+0x17000
        self.put64(self.update+0x18,self.actor)
        self.put64(self.actor,MAIN+0x4b25e18)
        self.put64(self.actor+0x270,self.db);self.put64(self.db+0x320,self.state)
        self.put64(self.state+0x18,self.actor);self.put64(self.state-0x1d50,MAIN+0x4b4c460)
        self.put64(self.state-0x1d40,self.resource);self.c.mem_write(self.resource+0x58,b'Player\0')
        self.put64(self.magic,MAIN+0x4b4dfc0);self.put64(self.magic+0x18,self.actor)
        self.put32(self.magic+0x1bbc,options.get('shown',self.current));self.put32(self.magic+0x1b90,options.get('busy',0))
        self.put64(MAIN+0x4c7e180,POOL+0x15000);self.put64(POOL+0x15000,self.gd)
        self.put64(MAIN+0x4c7e090,POOL+0x15100);self.put64(POOL+0x15100,self.ev)
        self.put64(MAIN+0x4e78e28,self.pouch)
        if options.get('bad_actor'):self.put64(self.actor,0)
        if options.get('bad_state'):self.put64(self.state-0x1d50,0)
        if options.get('bad_name'):self.c.mem_write(self.resource+0x58,b'Enemy!\0')
        if options.get('no_owner'):self.put64(self.update+0x18,0)
        if options.get('no_managers'):self.put64(MAIN+0x4c7e180,0)
        if options.get('bad_magic'):self.put64(self.magic,0)
        if options.get('bad_magic_owner'):self.put64(self.magic+0x18,0)
        if options.get('occupied_bridge'):self.put64(MAIN+0x4e9f900,0x12345678)
        self.c.hook_add(UC_HOOK_CODE,self.code)
        self.c.hook_add(UC_HOOK_INTR,self.svc)
    def put64(self,a,n):self.c.mem_write(a,struct.pack('<Q',n))
    def put32(self,a,n):self.c.mem_write(a,struct.pack('<I',n&0xffffffff))
    def reg(self,i):return self.c.reg_read(self.X0+i) if i<29 else self.c.reg_read(self.LR if i==30 else self.SP)
    def code(self,c,address,size,user):
        if address==STOP:c.emu_stop();return
        name=NATIVE.get(address-MAIN)
        if not name:return
        x=[self.reg(i) for i in range(4)]
        if name=='event':
            assert x[0]==self.ev and x[1]==0;result=self.options.get('event',0)
        elif name=='loading':
            assert x[0]==self.gd and x[2]==0xef2b60c2
            c.mem_write(x[1],bytes([self.options.get('loading',0)]));result=not self.options.get('bool_fail')
        elif name=='get':
            assert x[0]==self.gd and x[2]==self.pouch+0x3bc0
            assert x[3] in (0x39e8a20d,0xcbca2f4d)
            self.put32(x[1],self.maximum if x[3]==0x39e8a20d else self.current)
            result=not self.options.get('get_fail')
        elif name=='component':
            assert x[0]==self.actor;result=0 if self.options.get('no_magic') else self.magic
        elif name=='fill':
            assert x[0]==self.magic;result=0
        elif name=='set':
            assert x[0]==self.gd and x[1]==self.maximum and x[2]==self.pouch+0x3bc0 and x[3]==0xcbca2f4d
            result=0
        self.calls.append((name,x[3] if name in ('get','set') else 0))
        c.reg_write(self.X0,int(result));c.reg_write(self.PC,c.reg_read(self.LR))
    def svc(self,c,number,user):
        pc=c.reg_read(self.PC)
        instruction=struct.unpack('<I',c.mem_read(pc-4,4))[0]
        service=(instruction>>5)&0xffff
        if service==0x27:
            self.logs.append(bytes(c.mem_read(self.reg(0),self.reg(1))).decode());return
        if service==0x29:
            c.reg_write(self.X0,1 if self.options.get('title_error') else 0)
            c.reg_write(self.X0+1,0 if self.options.get('wrong_title') else TITLE);return
        assert service==6
        out,address=self.reg(0),self.reg(2)
        base,size,permission=POOL,0x20000,3
        if address==self.magic:
            if self.options.get('query_fail'):c.reg_write(self.X0,1);return
            if self.options.get('unreadable_magic'):permission=0
            if self.options.get('short_magic'):base,size=self.magic,0x1bbf
        elif address==MAIN+0x4e9f900:
            base,size,permission=MAIN+0x4e9f000,0x1000,3
            if self.options.get('bridge_readonly'):permission=1
        elif MOD<=address<MOD+0x10000:base,size,permission=MOD,0x1000,5
        elif address==MOD-1:base,size,permission=MAIN,0x3c47000,5
        else:base,size,permission=0,0x1000,0
        if self.options.get('no_main') and address==MOD-1:base,size,permission=0,0x1000,0
        c.mem_write(out,struct.pack('<QQIIIIII',base,size,0,0,permission,0,0,0));c.reg_write(self.X0,0)
    def run(self,entry,arg=None):
        self.c.reg_write(self.SP,STACK+0xf000);self.c.reg_write(self.LR,STOP)
        if arg is not None:self.c.reg_write(self.X0,arg)
        self.c.emu_start(MOD+entry,STOP+4,count=100000)
        assert self.c.reg_read(self.PC)==STOP,'Instruction bound exhausted'
    def ticks(self,n=3):
        self.put64(MOD+self.offsets['main'],MAIN)
        for unused in range(n):self.run(self.offsets['tick'],0 if self.options.get('null_update') else self.update)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--build',type=Path,default=ROOT/'out/build')
    p.add_argument('--reference-zip',type=Path)
    p.add_argument('--dependencies',type=Path)
    args=p.parse_args()
    if args.dependencies:sys.path.insert(0,str(args.dependencies))
    record=json.loads((args.build/'build-manifest.json').read_text())
    data=(args.build/'exefs/subsdk3').read_bytes();segments,init=load_nso(data)
    sym=record['symbols'];offsets={'main':sym['im_main']['address'],'resume':sym['im_resume']['address'],
                                'tick':sym['im_tick']['address'],'thunk':sym['im_actor_thunk']['address']}
    reference=None
    if args.reference_zip:
        with zipfile.ZipFile(args.reference_zip) as z:
            old=z.read(next(n for n in z.namelist() if n.endswith('/subsdk3')))
        reference=load_nso(old)[0]
    cases=[('normal',{},1,1),('normal-capacity',{'maximum':48},1,1),
           ('upgraded',{'maximum':480},1,1),('minimum',{'maximum':1,'current':0},1,1),
           ('empty',{'current':0},1,1),('full',{'current':96},0,0),
           ('display-lag',{'current':96,'shown':12},1,0),('stored-lag',{'shown':96},0,1),
           ('busy',{'busy':1},0,1),('negative-busy',{'busy':-1},1,1),
           ('no-meter',{'maximum':0},0,0),('negative-capacity',{'maximum':-1},0,0),
           ('oversized-capacity',{'maximum':481},0,0),('negative-current',{'current':-1},0,0),
           ('oversized-current',{'current':481},0,0),('negative-shown',{'shown':-1},0,1),
           ('display-above-max',{'shown':100},0,1)]
    cases += [(key,{key:True},0,0) for key in ['event','loading','bool_fail','get_fail','bad_actor','bad_state','bad_name','no_owner','no_managers','null_update']]
    cases += [(key,{key:True},0,1) for key in ['bad_magic','bad_magic_owner','no_magic','query_fail','unreadable_magic','short_magic']]
    passed=[]
    for label,options,fill,set_count in cases:
        w=World(segments,offsets,options);w.ticks()
        assert sum(n=='fill' for n,h in w.calls)==fill,label
        assert sum(n=='set' for n,h in w.calls)==set_count,label
        if reference:
            prior=World(reference,{'main':0x3400,'resume':0x3410,'tick':0x60,'thunk':0x10},options);prior.ticks()
            assert prior.calls==w.calls,('Observable working-module difference',label,prior.calls,w.calls)
        passed.append(label)
    w=World(segments,offsets,{});w.ticks(2);assert not w.calls
    w.ticks(1);assert any(n=='fill' for n,h in w.calls);passed.append('cadence')
    for options,expected in [({},True),({'wrong_title':True},False),({'title_error':True},False),
                             ({'no_main':True},False),({'wrong_fingerprint':True},False),
                             ({'bridge_readonly':True},False),({'occupied_bridge':True},False)]:
        w=World(segments,offsets,options);w.run(init)
        slot=struct.unpack('<Q',w.c.mem_read(MAIN+0x4e9f900,8))[0]
        assert (slot==MOD+offsets['thunk'])==expected,options
        if expected:
            resume=struct.unpack('<Q',w.c.mem_read(MOD+offsets['resume'],8))[0]
            assert resume==MAIN+0x3c46bd0
        passed.append('initializer-'+str(options))
    results={'checks_passed':len(passed),'checks':passed,'working_module_call_parity':bool(reference),
             'scope':'NSO metadata and ARM64 CPU behavior with modeled game APIs; NOT emulator/gameplay',
             'gameplay':'PENDING USER TEST','module_sha256':hashlib.sha256(data).hexdigest()}
    (args.build/'validation.json').write_text(json.dumps(results,indent=2))
    print('PASS',len(passed),'CPU/loader/model cases; working-module call parity:',bool(reference))
    print('Actual Lichii startup, gameplay and Radiance combination: PENDING USER TEST')


if __name__=='__main__':main()
