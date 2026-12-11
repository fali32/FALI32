"""FALI32 - Prueba 002: modelo abstracto del Hardware Manager.
No ejecuta instrucciones RISC-V ni algoritmos de vuelo. Los tiempos de CPU
son supuestos modificables, no mediciones de un procesador. Tareas independientes.
Despacho/preempcion sin coste, sin dependencias, buses ni perifericos reales.
"""
from dataclasses import dataclass

STEP = 5       # resolucion temporal, microsegundos
DURATION = 100_000  # 100 ms de llegadas; luego se vacian las colas
# nombre, periodo (us), tiempo CPU supuesto (us), plazo (us), prioridad (0=max)
TASKS = [
    ('GIRO',       250,  35,   250, 0),
    ('CONTROL',    250, 110,   250, 0),
    ('MANDO',     2000,  80,  2000, 1),
    ('TELEMETRIA',10000, 450, 10000, 2),
    ('REGISTRO',  10000, 650, 10000, 3),
]
BURST_PERIOD = 20_000
BURST_COUNT = 3
BURST_COST = 200
BURST_DEADLINE = 1000

@dataclass
class Job:
    name: str
    release: int
    cost: int
    deadline: int
    priority: int
    ident: int
    remaining: int
    finish: int = -1


def simulate(ncores, preemptive):
    jobs = []
    for name, period, cost, deadline, priority in TASKS:
        for t in range(0, DURATION, period):
            jobs.append(Job(name,t,cost,t+deadline,priority,len(jobs),cost))
    for t in range(0, DURATION, BURST_PERIOD):
        for _ in range(BURST_COUNT):
            jobs.append(Job('EVENTO',t,BURST_COST,t+BURST_DEADLINE,1,len(jobs),BURST_COST))
    assert all(j.release%STEP==0 and j.cost%STEP==0 and j.deadline%STEP==0 for j in jobs)
    jobs.sort(key=lambda j:(j.release,j.ident))
    ready=[]; running=[None]*ncores; i=0; t=0; busy=0; preemptions=0
    def rank(j): return (j.priority,j.deadline,j.release,j.ident)
    while i<len(jobs) or ready or any(running):
        while i<len(jobs) and jobs[i].release<=t:
            ready.append(jobs[i]); i+=1
        if preemptive:
            active=[j for j in running if j is not None]
            candidates=sorted(ready+active,key=rank)
            chosen=candidates[:ncores]
            selected={j.ident for j in chosen}
            for c,j in enumerate(running):
                if j is not None and j.ident not in selected:
                    preemptions+=1; running[c]=None
            ready=candidates[ncores:]
            occupied={j.ident for j in running if j is not None}
            new=iter(j for j in chosen if j.ident not in occupied)
            for c,j in enumerate(running):
                if j is None: running[c]=next(new,None)
        else:
            ready.sort(key=rank)
            for c,j in enumerate(running):
                if j is None and ready: running[c]=ready.pop(0)
        for c,j in enumerate(running):
            if j is None: continue
            busy+=STEP
            j.remaining-=STEP
            if j.remaining==0:
                j.finish=t+STEP; running[c]=None
        t+=STEP
    assert busy==sum(j.cost for j in jobs)
    assert all(j.finish>=j.release+j.cost for j in jobs)
    horizon=max(t,DURATION)
    late=sum(j.finish>j.deadline for j in jobs)
    print(f'\n{ncores} nucleo(s) | {"CON preempcion" if preemptive else "SIN preempcion"}')
    print(f'Tareas: {len(jobs)} | Fuera de plazo: {late} | Ocupacion media: {100*busy/(horizon*ncores):.1f}% | Preempciones: {preemptions}')
    print(f'{"Tarea":12} {"Total":>6} {"Tarde":>6} {"Max resp us":>12} {"Plazo us":>10}')
    for name in dict.fromkeys(j.name for j in jobs):
        subset=[j for j in jobs if j.name==name]
        print(f'{name:12} {len(subset):6} {sum(j.finish>j.deadline for j in subset):6} {max(j.finish-j.release for j in subset):12} {subset[0].deadline-subset[0].release:10}')
    return late

if __name__=='__main__':
    print('FALI32 - PRUEBA 002 | Modelo de planificacion, no simulacion de vuelo')
    print('Tiempos de CPU hipoteticos; despacho y cambios de contexto ideales.')
    print('Prioridad fija por tarea; desempate por plazo y orden de llegada.')
    for preemptive in (False,True):
        for n in (1,2,4): simulate(n,preemptive)
