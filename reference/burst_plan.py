"""Golden model for a limited AXI4 MM2S transfer.

Single outstanding AXI4 read burst, 32-bit aligned full-width INCR beats.
This is a software reference for testbench expectations, *not* synthesizable RTL.
"""
from dataclasses import dataclass

BEAT_BYTES = 4
MAX_BURST_BEATS = 16
AXI_BOUNDARY = 4096

@dataclass(frozen=True)
class Burst:
    addr: int
    beats: int

    @property
    def arlen(self) -> int:
        return self.beats - 1

    @property
    def arsize(self) -> int:
        return 2  # log2(4 bytes/beat)

    @property
    def arburst(self) -> int:
        return 1  # INCR

    def crosses_4k(self) -> bool:
        return (self.addr >> 12) != ((self.addr + BEAT_BYTES * self.beats - 1) >> 12)


def plan_bursts(src_addr: int, length_beats: int, *, max_burst: int = 16) -> list[Burst]:
    """Return ordered legal bursts; invalid requests raise ValueError."""
    if not isinstance(src_addr, int) or src_addr < 0 or src_addr > 0xffffffff:
        raise ValueError("src_addr must be a 32-bit unsigned address")
    if src_addr & (BEAT_BYTES - 1):
        raise ValueError("this project supports only 4-byte aligned addresses")
    if not isinstance(length_beats, int) or length_beats <= 0:
        raise ValueError("length_beats must be a positive integer")
    if max_burst <= 0 or max_burst > 256:
        raise ValueError("max_burst must be 1..256")
    if src_addr + length_beats * BEAT_BYTES > (1 << 32):
        raise ValueError("32-bit address space overflow")

    remaining = length_beats
    addr = src_addr
    result = []
    while remaining:
        # 4KB limit: count bytes from current address to end of its 4KB page.
        bytes_to_boundary = AXI_BOUNDARY - (addr & (AXI_BOUNDARY - 1))
        beats_to_boundary = bytes_to_boundary // BEAT_BYTES
        n = min(remaining, max_burst, beats_to_boundary)
        if n == 0:
            raise ValueError("cannot form legal 4KB-contained burst")
        burst = Burst(addr=addr, beats=n)
        assert not burst.crosses_4k()
        result.append(burst)
        remaining -= n
        addr += BEAT_BYTES * n
    return result


if __name__ == "__main__":
    for src, n in [(0x80000000, 1), (0x80000000, 17), (0x80000FF0, 8), (0x80000FFC, 2)]:
        print(f"start={src:08X} length={n} beats")
        for burst in plan_bursts(src, n):
            print(f"  ARADDR={burst.addr:08X} ARLEN={burst.arlen} beats={burst.beats}")
