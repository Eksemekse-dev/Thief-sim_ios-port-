import Foundation
import Metal

enum D3D11MetalProbe {
    enum ProbeError: LocalizedError {
        case noMetalDevice
        case unsupportedFormat(UInt32)
        case unsupportedTopology(UInt32)
        case bufferAllocationFailed
        case textureAllocationFailed
        case invalidDescriptor(String)

        var errorDescription: String? {
            switch self {
            case .noMetalDevice:
                return "No Metal device is available."
            case .unsupportedFormat(let format):
                return "DXGI format \\(format) has no mapping yet."
            case .unsupportedTopology(let topology):
                return "D3D11 topology \\(topology) has no mapping yet."
            case .bufferAllocationFailed:
                return "Metal could not allocate the test buffer."
            case .textureAllocationFailed:
                return "Metal could not allocate the test texture."
            case .invalidDescriptor(let reason):
                return reason
            }
        }
    }

    static func run() throws -> String {
        guard let device = MTLCreateSystemDefaultDevice() else {
            throw ProbeError.noMetalDevice
        }

        // DXGI_FORMAT_R8G8B8A8_UNORM (28) -> portable Rust mapping ID 1.
        let formatID = ts_d3d11_map_dxgi_format(28)
        guard formatID == 1 else { throw ProbeError.unsupportedFormat(28) }

        let bufferValidation = ts_d3d11_validate_buffer_desc(256, 2, 1, 0x10000)
        guard bufferValidation == 0 else {
            throw ProbeError.invalidDescriptor("Buffer descriptor rejected with code \\(bufferValidation)")
        }

        // D3D11_USAGE_DYNAMIC -> shared CPU-visible storage policy (ID 1).
        let storageID = ts_d3d11_map_buffer_storage(2, 0x10000)
        let bufferOptions: MTLResourceOptions = storageID == 1
            ? .storageModeShared
            : .storageModePrivate
        guard let buffer = device.makeBuffer(length: 256, options: bufferOptions) else {
            throw ProbeError.bufferAllocationFailed
        }

        let textureValidation = ts_d3d11_validate_texture2d_desc(4, 4, 1, 1, 28, 1)
        guard textureValidation == 0 else {
            throw ProbeError.invalidDescriptor("Texture descriptor rejected with code \\(textureValidation)")
        }

        let textureDescriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba8Unorm,
            width: 4,
            height: 4,
            mipmapped: false
        )
        textureDescriptor.usage = [.shaderRead, .renderTarget]
        guard let texture = device.makeTexture(descriptor: textureDescriptor) else {
            throw ProbeError.textureAllocationFailed
        }

        let triangleList = ts_d3d11_map_topology(4)
        guard triangleList == 4 else {
            throw ProbeError.unsupportedTopology(4)
        }

        return """
        Metal device: \\(device.name)
        Rust DXGI mapping: RGBA8_UNORM → MTLPixelFormat.rgba8Unorm
        Rust topology mapping: TRIANGLELIST → portable ID 4
        Buffer allocation: \\(buffer.length) bytes, storage policy ID \\(storageID)
        Texture allocation: \\(texture.width) × \\(texture.height), \\(texture.pixelFormat)
        Descriptor validation: Rust accepted buffer and texture descriptors.
        Result: mapping, descriptor validation and Metal allocation smoke test passed.
        """
    }
}
