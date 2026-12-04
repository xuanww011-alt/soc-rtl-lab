"""Run with: python3 -m unittest discover -s reference -p 'test_*.py' -v"""
import unittest
from burst_plan import plan_bursts
from apb_policy import route


class BurstPlanTests(unittest.TestCase):
    def test_single(self):
        b = plan_bursts(0x80000000, 1)
        self.assertEqual([(x.addr, x.beats, x.arlen) for x in b], [(0x80000000, 1, 0)])

    def test_burst16_plus_one(self):
        b = plan_bursts(0x80000000, 17)
        self.assertEqual([x.beats for x in b], [16, 1])
        self.assertEqual([x.addr for x in b], [0x80000000, 0x80000040])

    def test_boundary_ffc(self):
        b = plan_bursts(0x80000FFC, 2)
        self.assertEqual([(x.addr, x.beats) for x in b], [(0x80000FFC, 1), (0x80001000, 1)])

    def test_boundary_ff0(self):
        b = plan_bursts(0x80000FF0, 8)
        self.assertEqual([(x.addr, x.beats) for x in b], [(0x80000FF0, 4), (0x80001000, 4)])

    def test_40_beats(self):
        b = plan_bursts(0x80002000, 40)
        self.assertEqual([x.beats for x in b], [16, 16, 8])
        self.assertTrue(all(not x.crosses_4k() for x in b))

    def test_invalid(self):
        for addr, length in [(0x80000001, 2), (0x80000000, 0), (0xfffffffc, 2)]:
            with self.assertRaises(ValueError):
                plan_bursts(addr, length)


class APBPolicyTests(unittest.TestCase):
    def test_uart(self):
        r = route(0x40000008, is_write=True, wstrb=0xf)
        self.assertEqual((r.target, r.local_addr, r.slverr), ('uart', 0x08, False))

    def test_dma(self):
        r = route(0x40001004, is_write=False)
        self.assertEqual((r.target, r.local_addr), ('dma', 0x04))

    def test_partial_write_rejected(self):
        r = route(0x40000000, is_write=True, wstrb=0x1)
        self.assertTrue(r.slverr)
        self.assertEqual(r.target, 'error')

    def test_read_does_not_use_wstrb(self):
        self.assertFalse(route(0x40000004, is_write=False, wstrb=0).slverr)

    def test_misaligned(self):
        self.assertTrue(route(0x40000005, is_write=False).slverr)

    def test_full_address_decode(self):
        self.assertTrue(route(0x40002008, is_write=True, wstrb=0xf).slverr)


if __name__ == '__main__':
    unittest.main()
