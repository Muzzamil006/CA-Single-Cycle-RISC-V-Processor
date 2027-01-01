import sys,re
def reg(s): return int(s.strip()[1:])
def I(op,f3,rd,rs1,imm): return ((imm&0xfff)<<20)|(rs1<<15)|(f3<<12)|(rd<<7)|op
def R(f3,f7,rd,a,b): return (f7<<25)|(b<<20)|(a<<15)|(f3<<12)|(rd<<7)|0x33
def S(rs1,rs2,imm): return (((imm>>5)&0x7f)<<25)|(rs2<<20)|(rs1<<15)|(2<<12)|((imm&0x1f)<<7)|0x23
def B(f3,a,b,o): return (((o>>12)&1)<<31)|(((o>>5)&0x3f)<<25)|(b<<20)|(a<<15)|(f3<<12)|(((o>>1)&0xf)<<8)|(((o>>11)&1)<<7)|0x63
def assemble(lines):
    labels={};ins=[]
    for l in lines:
        l=l.split('#')[0].strip()
        if not l: continue
        while ':' in l:
            n,l=l.split(':',1); labels[n.strip()]=len(ins)*4; l=l.strip()
        if l: ins.append(l)
    out=[]
    for i,l in enumerate(ins):
        m,_,a=l.partition(' '); a=[x.strip() for x in a.split(',')]; pc=i*4
        if m=='addi': w=I(0x13,0,reg(a[0]),reg(a[1]),int(a[2]))
        elif m=='andi': w=I(0x13,7,reg(a[0]),reg(a[1]),int(a[2]))
        elif m=='ori': w=I(0x13,6,reg(a[0]),reg(a[1]),int(a[2]))
        elif m=='add': w=R(0,0,reg(a[0]),reg(a[1]),reg(a[2]))
        elif m=='sll': w=R(1,0,reg(a[0]),reg(a[1]),reg(a[2]))
        elif m in('lw','sw'):
            mm=re.match(r'(-?\d+)\((x\d+)\)',a[1]); imm=int(mm.group(1)); rs=reg(mm.group(2))
            w=I(3,2,reg(a[0]),rs,imm) if m=='lw' else S(rs,reg(a[0]),imm)
        elif m in('beq','blt'):
            w=B(0 if m=='beq' else 4,reg(a[0]),reg(a[1]),labels[a[2]]-pc)
        else: raise Exception(l)
        out.append(w)
    return out
def write(words,fn):
    with open(fn,'w') as f:
        for w in words:
            for b in range(4): f.write('%02x\n'%((w>>(8*b))&0xff))
src=open('stack_demo.s').read()
real=assemble(src.splitlines())
write(real,'stack_demo.mem')
sim=assemble([l.replace('addi x22, x0, 1220','addi x22, x0, 2').replace('addi x21, x0, 12','addi x21, x0, 1') for l in src.splitlines()])
write(sim,'stack_demo_sim.mem')
print(len(real),'instructions')
