"""FALI32: modelo temporal discreto, no RTL ni medicion fisica."""
SAMPLE = bytes.fromhex('1234abcd5678')
SPI_END, MANAGER, CONTEXT, PERIOD = 560, 2, 32, 12500
METHODS = ('Directo', 'DMA streaming', 'DMA posterior')
CASES = ((False, False, False), (True, False, False),
         (True, True, False), (True, True, True))


def run(method, busy, preempt, contention):
    rx = bytearray()
    ram = [None, None]
    read = []
    ready = start = grant = None
    stalls = 0
    for c in range(1, PERIOD + 1):
        blocked = contention and (401 <= c <= 408 or 561 <= c <= 576 or 609 <= c <= 616)
        if 160 <= c <= SPI_END and c % 80 == 0:
            rx.append(SAMPLE[c // 80 - 2])
        if method == 0 and c == SPI_END:
            ready = c
        if method != 0:
            first = 401 if method == 1 else 561
            if ram[0] is None and c >= first:
                if blocked:
                    stalls += 1
                else:
                    ram[0] = bytes(rx[:4])
            elif ram[0] is not None and ram[1] is None and c > SPI_END:
                if blocked:
                    stalls += 1
                else:
                    ram[1] = bytes(rx[4:6])
                    ready = c
        if ready is not None and grant is None and start is None and c >= ready + MANAGER:
            if not busy or c >= 800:
                grant = c
            elif preempt:
                start = c
        if start is not None and grant is None and c == start + CONTEXT:
            grant = c
        if grant is not None and c > grant:
            if method != 0 and blocked:
                stalls += 1
            else:
                read.append(bytes(rx[:4] if not read else rx[4:6]) if method == 0 else ram[len(read)])
                if len(read) == 2:
                    assert b''.join(read) == SAMPLE
                    return c, ready, grant, stalls, start is not None
    raise RuntimeError('No termino antes de la siguiente muestra')

if __name__ == '__main__':
    for i, flags in enumerate(CASES):
        print(f'Caso {i+1}: ocupado={int(flags[0])} preempcion={int(flags[1])} contencion={int(flags[2])}')
        for m, name in enumerate(METHODS):
            c,r,g,s,p=run(m,*flags)
            print(f'{name:15} total={c:4} listo={r:4} asignado={g:4} espera_bram={s:2} preempt={int(p)}')
    assert [run(m,*CASES[0])[0] for m in range(3)] == [564,565,566]
    print('FALI32: DATOS CORRECTOS EN LOS 12 ENSAYOS')
