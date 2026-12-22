use std::ffi::CStr;
use std::fs::{create_dir_all, OpenOptions};
use std::io::Write;
use std::os::raw::c_char;
use std::path::Path;
use std::time::{SystemTime, UNIX_EPOCH};

const MODE_AOT: i32 = 0;
const MODE_JIT: i32 = 1;

fn write_log(path: &str, level: &str, message: &str) -> i32 {
    let log_path = Path::new(path);
    if let Some(parent) = log_path.parent() {
        if create_dir_all(parent).is_err() { return -2; }
    }
    let timestamp = SystemTime::now().duration_since(UNIX_EPOCH)
        .map(|d| d.as_secs()).unwrap_or(0);
    match OpenOptions::new().create(true).append(true).open(log_path) {
        Ok(mut file) => {
            if writeln!(file, "{} [{}] [rust-runtime] {}", timestamp, level, message).is_ok() { 0 } else { -3 }
        }
        Err(_) => -4,
    }
}

#[no_mangle]
pub unsafe extern "C" fn ts_runtime_start(log_path: *const c_char, mode: i32) -> i32 {
    if log_path.is_null() { return -1; }
    let path = match CStr::from_ptr(log_path).to_str() { Ok(v) => v, Err(_) => return -1 };
    write_log(path, "INFO", "Runtime bootstrap requested");
    write_log(path, "INFO", &format!("Target architecture: {}", std::env::consts::ARCH));
    match mode {
        MODE_AOT => {
            write_log(path, "INFO", "Execution mode: AOT");
            write_log(path, "WARN", "AOT translator backend is a scaffold; no x86-64 translation is implemented yet.");
            0
        }
        MODE_JIT => {
            write_log(path, "WARN", "Execution mode: JIT requested");
            write_log(path, "ERROR", "JIT execution is unavailable in this iOS build; dynamic executable memory is restricted.");
            -10
        }
        _ => {
            write_log(path, "ERROR", "Unknown execution mode");
            -5
        }
    }
}

#[no_mangle]
pub unsafe extern "C" fn ts_runtime_log(log_path: *const c_char, level: i32, message: *const c_char) -> i32 {
    if log_path.is_null() || message.is_null() { return -1; }
    let path = match CStr::from_ptr(log_path).to_str() { Ok(v) => v, Err(_) => return -1 };
    let msg = match CStr::from_ptr(message).to_str() { Ok(v) => v, Err(_) => return -1 };
    let label = match level { 0 => "DEBUG", 1 => "INFO", 2 => "WARN", _ => "ERROR" };
    write_log(path, label, msg)
}


/// Static Direct3D 11 -> Metal capability catalogue.
/// This is an inspection scaffold, not an executing graphics translator.
#[no_mangle]
pub extern "C" fn ts_d3d11_catalog_json() -> *const c_char {
    static CATALOG: &[u8] = concat!(r#"[
      {"name":"ID3D11Device::CreateBuffer","group":"Resources","metal":"MTLDevice.makeBuffer","status":"partial","note":"Create a Metal buffer; map D3D usage and CPU access flags."},
      {"name":"ID3D11Device::CreateTexture2D","group":"Textures","metal":"MTLDevice.makeTexture","status":"partial","note":"Translate DXGI format, dimensions, mip levels and usage."},
      {"name":"ID3D11Device::CreateShaderResourceView","group":"Resources","metal":"MTLTexture / MTLBuffer view","status":"planned","note":"Create a typed resource view; format reinterpretation needs validation."},
      {"name":"ID3D11Device::CreateRenderTargetView","group":"Render targets","metal":"MTLTexture render-target usage","status":"planned","note":"Configure a texture for color or depth attachment use."},
      {"name":"ID3D11Device::CreateDepthStencilView","group":"Render targets","metal":"MTLTexture depth-stencil usage","status":"planned","note":"Map depth/stencil format and attachment configuration."},
      {"name":"ID3D11DeviceContext::IASetVertexBuffers","group":"Input assembler","metal":"MTLRenderCommandEncoder.setVertexBuffer","status":"planned","note":"Bind vertex buffers and offsets."},
      {"name":"ID3D11DeviceContext::IASetIndexBuffer","group":"Input assembler","metal":"MTLRenderCommandEncoder.setIndexBuffer","status":"planned","note":"Bind index buffer and translate DXGI index format."},
      {"name":"ID3D11DeviceContext::IASetPrimitiveTopology","group":"Input assembler","metal":"MTLPrimitiveType","status":"partial","note":"Map primitive topology; unsupported topologies need emulation."},
      {"name":"ID3D11DeviceContext::VSSetShader","group":"Shaders","metal":"MTLRenderPipelineState","status":"planned","note":"Requires HLSL-to-MSL shader translation and pipeline creation."},
      {"name":"ID3D11DeviceContext::PSSetShader","group":"Shaders","metal":"MTLRenderPipelineState","status":"planned","note":"Pixel shader is compiled as part of a Metal render pipeline."},
      {"name":"ID3D11DeviceContext::RSSetViewports","group":"Rasterizer","metal":"MTLViewport","status":"planned","note":"Convert viewport coordinates and depth range."},
      {"name":"ID3D11DeviceContext::RSSetScissorRects","group":"Rasterizer","metal":"MTLScissorRect","status":"planned","note":"Convert scissor rectangles and clamp to render target."},
      {"name":"ID3D11DeviceContext::OMSetRenderTargets","group":"Output merger","metal":"MTLRenderPassDescriptor","status":"planned","note":"Build color/depth attachment descriptors."},
      {"name":"ID3D11DeviceContext::OMSetBlendState","group":"Output merger","metal":"MTLRenderPipelineColorAttachmentDescriptor","status":"planned","note":"Map blend factors, operations and write masks."},
      {"name":"ID3D11DeviceContext::OMSetDepthStencilState","group":"Output merger","metal":"MTLDepthStencilState","status":"planned","note":"Map depth compare, write and stencil operations."},
      {"name":"ID3D11DeviceContext::Draw","group":"Draw calls","metal":"MTLRenderCommandEncoder.drawPrimitives","status":"planned","note":"Issue non-indexed draw with translated pipeline and bindings."},
      {"name":"ID3D11DeviceContext::DrawIndexed","group":"Draw calls","metal":"MTLRenderCommandEncoder.drawIndexedPrimitives","status":"planned","note":"Issue indexed draw; validate index type and base vertex."},
      {"name":"ID3D11DeviceContext::ClearRenderTargetView","group":"Clears","metal":"MTLRenderCommandEncoder.clearColorAttachments","status":"manual","note":"Usually implemented with a render-pass load action or clear draw."},
      {"name":"ID3D11DeviceContext::ClearDepthStencilView","group":"Clears","metal":"MTLRenderPassAttachmentDescriptor.clearDepth","status":"manual","note":"Use depth/stencil attachment load actions."},
      {"name":"IDXGISwapChain::Present","group":"Presentation","metal":"CAMetalLayer drawable presentation","status":"manual","note":"Requires a CAMetalLayer-backed view and frame pacing."}
    ]"#, "\0").as_bytes();
    CATALOG.as_ptr() as *const c_char
}

/// Portable internal IDs returned by the D3D11 mapping layer.
/// These are deliberately not Metal enum raw values; Swift maps them to SDK types.
#[no_mangle]
pub extern "C" fn ts_d3d11_map_dxgi_format(dxgi_format: u32) -> i32 {
    match dxgi_format {
        28 => 1, // DXGI_FORMAT_R8G8B8A8_UNORM -> MTLPixelFormat.rgba8Unorm
        87 => 2, // DXGI_FORMAT_B8G8R8A8_UNORM -> MTLPixelFormat.bgra8Unorm
        41 => 3, // DXGI_FORMAT_R32_FLOAT -> MTLPixelFormat.r32Float
        40 => 4, // DXGI_FORMAT_D32_FLOAT -> MTLPixelFormat.depth32Float
        _ => 0,
    }
}

/// D3D11_PRIMITIVE_TOPOLOGY -> portable topology ID.
#[no_mangle]
pub extern "C" fn ts_d3d11_map_topology(topology: u32) -> i32 {
    match topology {
        1 => 1, // POINTLIST
        2 => 2, // LINELIST
        3 => 3, // LINESTRIP
        4 => 4, // TRIANGLELIST
        5 => 5, // TRIANGLESTRIP
        _ => 0,
    }
}

/// D3D11_USAGE -> portable storage policy: 1=shared, 2=private, 3=staging.
#[no_mangle]
pub extern "C" fn ts_d3d11_map_buffer_storage(usage: u32, cpu_access_flags: u32) -> i32 {
    match usage {
        0 => if cpu_access_flags == 0 { 2 } else { 1 }, // DEFAULT
        1 => 2, // IMMUTABLE
        2 => 1, // DYNAMIC
        3 => 3, // STAGING
        _ => 0,
    }
}

#[cfg(test)]
mod d3d11_mapping_tests {
    use super::*;

    #[test]
    fn maps_common_dxgi_formats() {
        assert_eq!(ts_d3d11_map_dxgi_format(28), 1);
        assert_eq!(ts_d3d11_map_dxgi_format(87), 2);
        assert_eq!(ts_d3d11_map_dxgi_format(41), 3);
        assert_eq!(ts_d3d11_map_dxgi_format(40), 4);
        assert_eq!(ts_d3d11_map_dxgi_format(999), 0);
    }

    #[test]
    fn maps_common_primitive_topologies() {
        assert_eq!(ts_d3d11_map_topology(1), 1);
        assert_eq!(ts_d3d11_map_topology(4), 4);
        assert_eq!(ts_d3d11_map_topology(5), 5);
        assert_eq!(ts_d3d11_map_topology(99), 0);
    }

    #[test]
    fn maps_buffer_storage_policies() {
        assert_eq!(ts_d3d11_map_buffer_storage(0, 0), 2);
        assert_eq!(ts_d3d11_map_buffer_storage(2, 0x10000), 1);
        assert_eq!(ts_d3d11_map_buffer_storage(3, 0x20000), 3);
        assert_eq!(ts_d3d11_map_buffer_storage(99, 0), 0);
    }
}


/// Validate the subset of D3D11_BUFFER_DESC fields currently understood.
/// Return 0 when valid; negative values identify the first invalid field.
#[no_mangle]
pub extern "C" fn ts_d3d11_validate_buffer_desc(
    byte_width: u32,
    usage: u32,
    bind_flags: u32,
    cpu_access_flags: u32,
) -> i32 {
    if byte_width == 0 { return -1; }
    if byte_width > 0x80000000 { return -2; }
    if usage > 3 { return -3; }
    if cpu_access_flags & !0x30000 != 0 { return -4; }
    let cpu_read = cpu_access_flags & 0x10000 != 0;
    let cpu_write = cpu_access_flags & 0x20000 != 0;
    match usage {
        0 if cpu_read || cpu_write => return -5, // DEFAULT
        1 if cpu_read || cpu_write => return -5, // IMMUTABLE
        1 if bind_flags == 0 => return -6,       // IMMUTABLE needs a bind/misc use
        2 if !cpu_write || cpu_read => return -7, // DYNAMIC is CPU-write only
        3 if bind_flags != 0 => return -8,       // STAGING cannot be pipeline-bound
        _ => {}
    }
    0
}

/// Validate a deliberately limited 2D texture descriptor.
#[no_mangle]
pub extern "C" fn ts_d3d11_validate_texture2d_desc(
    width: u32,
    height: u32,
    mip_levels: u32,
    array_size: u32,
    dxgi_format: u32,
    sample_count: u32,
) -> i32 {
    if width == 0 || height == 0 { return -1; }
    if width > 16384 || height > 16384 { return -2; }
    if mip_levels == 0 || mip_levels > 15 { return -3; }
    if array_size == 0 || array_size > 2048 { return -4; }
    if ts_d3d11_map_dxgi_format(dxgi_format) == 0 { return -5; }
    if sample_count != 1 && sample_count != 2 && sample_count != 4 && sample_count != 8 { return -6; }
    if sample_count > 1 && mip_levels != 1 { return -7; }
    0
}


#[cfg(test)]
mod d3d11_descriptor_tests {
    use super::*;

    #[test]
    fn validates_buffer_descriptors() {
        assert_eq!(ts_d3d11_validate_buffer_desc(256, 2, 1, 0x10000), 0);
        assert_eq!(ts_d3d11_validate_buffer_desc(0, 0, 1, 0), -1);
        assert_eq!(ts_d3d11_validate_buffer_desc(256, 0, 1, 0x20000), -5);
        assert_eq!(ts_d3d11_validate_buffer_desc(256, 2, 1, 0), -7);
        assert_eq!(ts_d3d11_validate_buffer_desc(256, 3, 1, 0), -8);
    }

    #[test]
    fn validates_texture_descriptors() {
        assert_eq!(ts_d3d11_validate_texture2d_desc(256, 256, 1, 1, 28, 1), 0);
        assert_eq!(ts_d3d11_validate_texture2d_desc(0, 256, 1, 1, 28, 1), -1);
        assert_eq!(ts_d3d11_validate_texture2d_desc(256, 256, 1, 1, 999, 1), -5);
        assert_eq!(ts_d3d11_validate_texture2d_desc(256, 256, 2, 1, 28, 4), -7);
    }
}
