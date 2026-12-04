"""Reference for the local project's APB4-like to APB3 routing policy."""
from dataclasses import dataclass

UART_BASE = 0x40000000
DMA_BASE = 0x40001000
WINDOW_SIZE = 0x100

@dataclass(frozen=True)
class Route:
    target: str  # "uart", "dma", or "error"
    local_addr: int
    slverr: bool


def route(addr: int, *, is_write: bool, wstrb: int = 0xf) -> Route:
    """Project-level rule: only full-word writes, 4-byte aligned."""
    if not isinstance(addr, int) or not 0 <= addr <= 0xffffffff:
        return Route("error", 0, True)
    if addr & 3:
        return Route("error", 0, True)
    if is_write and wstrb != 0xf:
        return Route("error", 0, True)
    if UART_BASE <= addr < UART_BASE + WINDOW_SIZE:
        return Route("uart", addr - UART_BASE, False)
    if DMA_BASE <= addr < DMA_BASE + WINDOW_SIZE:
        return Route("dma", addr - DMA_BASE, False)
    return Route("error", 0, True)
