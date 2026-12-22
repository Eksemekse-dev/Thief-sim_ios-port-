#ifndef THIEFSIM_RUNTIME_H
#define THIEFSIM_RUNTIME_H
#include <stdint.h>
int32_t ts_runtime_start(const char *log_path, int32_t mode);
int32_t ts_runtime_log(const char *log_path, int32_t level, const char *message);
const char *ts_d3d11_catalog_json(void);\n#endif
