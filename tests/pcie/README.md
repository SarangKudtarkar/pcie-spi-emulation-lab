# PCIe Verification Plan

Planned real endpoint tests:

- PCIe enumeration
- Configuration space access
- BAR sizing and assignment
- BAR register reads
- BAR register writes
- Invalid BAR address
- Back-to-back BAR accesses
- Reset and re-enumeration
- MSI interrupt
- Error handling

Use a PCIe Root Complex model and a supported endpoint implementation.
Do not report these tests as passing until the real endpoint is integrated.
