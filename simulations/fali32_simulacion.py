"""FALI32: modelo funcional educativo, no RTL ni modelo de tiempos físicos.
RV32I parcial: ADDI, ADD, BNE, SW, EBREAK (fin de tarea en este modelo).
MMIO experimental: 0x100 suspende la tarea N ciclos; 0x104 y 0x108 son salidas.
Cada instrucción consume un ciclo ideal; despacho instantáneo al inicio del ciclo.
No hay preempción de tareas activas, FPU, memoria/bus con latencias ni interrupciones reales.
"""
from dataclasses import dataclass, field


def addi(rd, rs, imm): return ((imm & 0xfff)<<20)|(rs<<15)|(rd<<7)|0x13
def add(rd,a,b): return (b<<20)|(a<<15)|(rd<<7)|0x33
def sw(rs, addr): return ((addr>>5)<<25)|(rs<<20)|(2<<12)|((addr&31)<<7)|0x23
def bne(a,b,off):
    u=off&0x1fff
    return ((u>>12&1)<<31)|((u>>5&63)<<25)|(b<<20)|(a<<15)|(1<<12)|((u>>1&15)<<8)|((u>>11&1)<<7)|0x63
END=0x00100073

def signed(v,bits): return v-(1<<bits) if v&(1<<(bits-1)) else v

@dataclass
class Task:
    name: str
    priority: int
    code: list
    pc: int=0
    x: list=field(default_factory=lambda:[0]*32)
    state: str='ready'
    wake: int=0
    done: int=-1


def simulate(ncores=2):
    led=Task('LED',0,[addi(1,0,1),sw(1,0x104),addi(2,0,8),sw(2,0x100),addi(1,0,0),sw(1,0x104),END])
    calc=Task('SUMA',1,[addi(1,0,5),addi(2,0,0),add(2,2,1),addi(1,1,-1),bne(1,0,-8),sw(2,0x108),END])
    bg=Task('AUX',2,[addi(1,0,7),addi(1,1,2),sw(1,0x10c),END],state='blocked')
    verify=Task('VERIF',1,[addi(1,0,1),sw(1,0x110),END],state='blocked')
    tasks=[led,calc,bg,verify]; cores=[None]*ncores; out={}; log=[]; trace=[]
    for cycle in range(100):
        if cycle==5: bg.state='ready'; log.append((cycle,'Evento externo: AUX lista'))
        for t in tasks:
            if t.state=='waiting' and cycle>=t.wake:
                t.state='ready'; log.append((cycle,f'{t.name} despierta'))
        for i in range(ncores):
            if cores[i] is None:
                ready=sorted((t for t in tasks if t.state=='ready'), key=lambda t:t.priority)
                if ready:
                    t=ready[0]; t.state='running'; cores[i]=t
                    log.append((cycle,f'C{i+1} recibe {t.name}, PC={t.pc}'))
        trace.append((cycle,*(t.name if t else '-' for t in cores)))
        for i,t in enumerate(cores):
            if t is None: continue
            w=t.code[t.pc//4]; op=w&127; rd=(w>>7)&31; a=(w>>15)&31; b=(w>>20)&31; f=(w>>12)&7; pc=t.pc; t.pc+=4
            if w==END:
                t.state='done'; t.done=cycle; cores[i]=None; log.append((cycle,f'{t.name} termina en C{i+1}'))
                if t is calc: verify.state='ready'; log.append((cycle,'Dependencia cumplida: VERIF lista'))
            elif op==0x13 and f==0:
                t.x[rd]=(t.x[a]+signed(w>>20,12))&0xffffffff
            elif op==0x33 and f==0 and w>>25==0:
                t.x[rd]=(t.x[a]+t.x[b])&0xffffffff
            elif op==0x63 and f==1:
                offset=((w>>31)<<12)|((w>>25&63)<<5)|((w>>8&15)<<1)|((w>>7&1)<<11)
                if t.x[a]!=t.x[b]: t.pc=pc+signed(offset,13)
            elif op==0x23 and f==2:
                addr=t.x[a]+signed(((w>>25)<<5)|((w>>7)&31),12); val=t.x[b]
                if addr==0x100:
                    t.state='waiting'; t.wake=cycle+1+val; cores[i]=None
                    log.append((cycle,f'{t.name} espera {val} ciclos y libera C{i+1}'))
                else:
                    out[addr]=val; log.append((cycle,f'{t.name} salida {addr:#x}={val}'))
            else: raise ValueError(hex(w))
            t.x[0]=0
        if all(t.state=='done' for t in tasks): break
    else: raise RuntimeError('Timeout')
    assert out=={0x104:0,0x108:15,0x10c:9,0x110:1}
    assert verify.done>calc.done
    assert led.x[1]==0
    print(f'\n{ncores} núcleo(s): {cycle+1} ciclos ideales, {sum(c!= "-" for row in trace for c in row[1:])} instrucciones ejecutadas')
    for c,msg in log: print(f'{c:2}: {msg}')
    print('Salidas verificadas: LED=0, SUMA=15, AUX=9, VERIF=1')
    return trace,log

if __name__=='__main__':
    simulate(2)
    simulate(1)
