#pragma once

#include <cstdint>
#include <string>
#include <vector>

struct UE2PackageSummary {
    uint32_t signature = 0;
    uint16_t package_version = 0;
    uint16_t licensee_version = 0;
    uint32_t package_flags = 0;
    int32_t name_count = 0;
    int32_t name_offset = 0;
    int32_t export_count = 0;
    int32_t export_offset = 0;
    int32_t import_count = 0;
    int32_t import_offset = 0;
    std::vector<std::string> names;
    std::string error;
};

UE2PackageSummary ue2_parse_package(const char* file_path, int32_t max_names = 256);
