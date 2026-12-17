#include "ue2_loader.hpp"

#include <cstring>
#include <fstream>

namespace {

constexpr uint32_t kUE2Signature = 0x9E2A83C1u;

template <typename T>
bool read_le(std::ifstream& in, T& out) {
    in.read(reinterpret_cast<char*>(&out), sizeof(T));
    return static_cast<bool>(in);
}

bool read_compact_index(std::ifstream& in, int32_t& out) {
    uint8_t b0 = 0;
    if (!read_le(in, b0)) return false;

    const bool negative = (b0 & 0x80) != 0;
    int32_t value = b0 & 0x3F;
    int shift = 6;

    if ((b0 & 0x40) != 0) {
        for (int i = 0; i < 4; ++i) {
            uint8_t b = 0;
            if (!read_le(in, b)) return false;
            value |= static_cast<int32_t>(b & 0x7F) << shift;
            shift += 7;
            if ((b & 0x80) == 0) break;
        }
    }

    out = negative ? -value : value;
    return true;
}

bool read_fstring(std::ifstream& in, uint16_t package_version, std::string& out) {
    out.clear();
    int32_t length = 0;
    if (package_version >= 64) {
        if (!read_compact_index(in, length)) return false;
    } else {
        if (!read_le(in, length)) return false;
    }

    if (length == 0) return true;
    if (length > 0 && length <= 4096) {
        out.resize(static_cast<size_t>(length));
        in.read(out.data(), length);
        if (!in) return false;
        if (!out.empty() && out.back() == '\0') out.pop_back();
        return true;
    }
    if (length < 0 && length >= -4096) {
        const int32_t chars = -length;
        for (int32_t i = 0; i < chars; ++i) {
            uint16_t ch = 0;
            if (!read_le(in, ch)) return false;
            if (ch != 0) out.push_back(ch < 128 ? static_cast<char>(ch) : '?');
        }
        return true;
    }
    return false;
}

}

UE2PackageSummary ue2_parse_package(const char* file_path, int32_t max_names) {
    UE2PackageSummary result;
    if (!file_path || file_path[0] == '\0') {
        result.error = "Empty file path";
        return result;
    }

    std::ifstream in(file_path, std::ios::binary);
    if (!in) {
        result.error = "Unable to open package file";
        return result;
    }

    if (!read_le(in, result.signature) ||
        !read_le(in, result.package_version) ||
        !read_le(in, result.licensee_version) ||
        !read_le(in, result.package_flags) ||
        !read_le(in, result.name_count) ||
        !read_le(in, result.name_offset) ||
        !read_le(in, result.export_count) ||
        !read_le(in, result.export_offset) ||
        !read_le(in, result.import_count) ||
        !read_le(in, result.import_offset)) {
        result.error = "File truncated while reading UE2 header";
        return result;
    }

    if (result.signature != kUE2Signature) {
        result.error = "Invalid UE2 signature (expected 0x9E2A83C1)";
        return result;
    }

    if (result.name_count < 0 || result.name_offset < 0) {
        result.error = "Invalid name table metadata";
        return result;
    }

    in.seekg(result.name_offset, std::ios::beg);
    if (!in) {
        result.error = "Failed to seek to name table";
        return result;
    }

    const int32_t limit = (max_names > 0 && max_names < result.name_count)
        ? max_names
        : result.name_count;
    result.names.reserve(static_cast<size_t>(limit));

    for (int32_t i = 0; i < limit; ++i) {
        std::string entry;
        uint32_t name_flags = 0;
        if (!read_fstring(in, result.package_version, entry) || !read_le(in, name_flags)) {
            result.error = "Failed while reading name table entry";
            break;
        }
        result.names.push_back(std::move(entry));
    }

    return result;
}
