#ifndef THIEFSIM_RUNTIME_H
#define THIEFSIM_RUNTIME_H
#include <stdint.h>
int32_t ts_runtime_start(const char *log_path, int32_t mode);
int32_t ts_runtime_log(const char *log_path, int32_t level, const char *message);
const char *ts_d3d11_catalog_json(void);
int32_t ts_d3d11_map_dxgi_format(uint32_t dxgi_format);
int32_t ts_d3d11_map_topology(uint32_t topology);
int32_t ts_d3d11_map_buffer_storage(uint32_t usage, uint32_t cpu_access_flags);
#endif
