#ifndef THIEFSIM_RUNTIME_H
#define THIEFSIM_RUNTIME_H
#include <stdint.h>
int32_t ts_runtime_start(const char *log_path, int32_t mode);
int32_t ts_runtime_log(const char *log_path, int32_t level, const char *message);
const char *ts_d3d11_catalog_json(void);
int32_t ts_d3d11_map_dxgi_format(uint32_t dxgi_format);
int32_t ts_d3d11_map_topology(uint32_t topology);
int32_t ts_d3d11_map_buffer_storage(uint32_t usage, uint32_t cpu_access_flags);
int32_t ts_d3d11_validate_buffer_desc(uint32_t byte_width, uint32_t usage, uint32_t bind_flags, uint32_t cpu_access_flags);
int32_t ts_d3d11_validate_texture2d_desc(uint32_t width, uint32_t height, uint32_t mip_levels, uint32_t array_size, uint32_t dxgi_format, uint32_t sample_count);
#endif
