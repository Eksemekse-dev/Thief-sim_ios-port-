# D3D11 to Metal mapping prototype

This is an early descriptor-mapping and allocation smoke-test layer, not a Direct3D 11 implementation.

## Implemented now

- Rust C ABI maps selected DXGI formats to portable internal IDs:
  - 28 (R8G8B8A8_UNORM) -> 1
  - 87 (B8G8R8A8_UNORM) -> 2
  - 41 (R32_FLOAT) -> 3
  - 40 (D32_FLOAT) -> 4
- Rust maps the common D3D11 primitive topologies: point list, line list/strip, triangle list/strip.
- Rust maps basic D3D11 usage values to a portable storage policy.
- Swift calls those Rust mappings, creates a small Metal buffer and RGBA8 texture, and reports the selected Metal device.
- Rust unit tests cover supported and unsupported mapping values. The manual iOS workflow runs these tests before cross-compiling the static library.

## Not implemented

There is no COM-compatible ID3D11Device or ID3D11DeviceContext, no resource lifetime model, no HLSL-to-MSL compiler, no render pipeline cache, no command encoder translation, no swapchain/presentation path, and no game frame is rendered. The smoke test only verifies that selected mapping results can be used to allocate Metal resources.

## Next engineering steps

1. Define D3D11 resource descriptors and validate dimensions, formats, bind flags and CPU access flags.
2. Add buffer/texture wrappers with ownership and lifetime tracking.
3. Translate input-assembler and render-state calls into a Metal command queue/encoder.
4. Add shader translation and pipeline-state caching.
5. Implement a CAMetalLayer presentation path and a frame capture test.
6. Only then connect an API compatibility layer to actual game calls.

## Descriptor validation added

The Rust layer now validates a limited subset of D3D11 buffer and 2D texture descriptors before the Swift Metal smoke test allocates resources. It rejects zero/oversized dimensions, unsupported mapped formats, invalid sample/mipmap combinations, unknown usage values, and incompatible CPU-access/bind combinations. This is intentionally a subset: full D3D11 validation also depends on device feature levels, format support, misc flags, initial data, and resource-specific rules.

The Swift smoke test now calls both Rust validators before allocating its test buffer and texture. This remains a test harness, not a COM D3D11 device implementation.
