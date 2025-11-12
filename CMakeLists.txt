cmake_minimum_required(VERSION 3.20)

project(
    dega_cuda_project
    LANGUAGES
    CXX
    CUDA
)

# Recommended: user may supply CMAKE_BUILD_TYPE; default to Debug for single-config generators
if(NOT CMAKE_BUILD_TYPE)
    set(
        CMAKE_BUILD_TYPE
        "Debug"
        CACHE STRING
        "Build type (Debug, Release, RelWithDebInfo, ...)."
        FORCE
    )
endif()

# Default CUDA architectures (can be overridden on the command line)
if(NOT CMAKE_CUDA_ARCHITECTURES)
    set(
        CMAKE_CUDA_ARCHITECTURES
        "75;80;86"
        CACHE STRING
        "CUDA architectures to build for (semicolon-separated list, e.g. 75;80;86)."
    )
endif(NOT CMAKE_CUDA_ARCHITECTURES)

# CUDA language standard
set(
    CMAKE_CUDA_STANDARD
    17
    CACHE STRING
    "CUDA language standard to use (e.g. 11, 14, 17)."
)

set(
    CMAKE_CUDA_STANDARD_REQUIRED
    ON
    CACHE BOOL
    "Require the requested CUDA language standard."
)

# C++ language standard
set(
    CMAKE_CXX_STANDARD
    17
    CACHE STRING
    "C++ language standard to use (e.g. 11, 14, 17, 20)."
)

set(
    CMAKE_CXX_STANDARD_REQUIRED
    ON
    CACHE BOOL
    "Require the requested C++ language standard."
)

# Enable separable compilation (if desired)
set(
    CMAKE_CUDA_SEPARABLE_COMPILATION
    ON
    CACHE BOOL
    "Enable CUDA separable compilation (device code separation)."
)

# Optional: provide a cache variable to append extra generic CUDA flags (if needed)
set(
    CMAKE_CUDA_FLAGS
    ""
    CACHE STRING
    "Extra flags to pass to the CUDA compiler (nvcc). Prefer target_compile_options where possible."
)

# Find CUDA toolkit (provides CUDA::cudart and CUDAToolkit_VERSION)
find_package(
    CUDAToolkit
    REQUIRED
)

# ---- source grouping (keeps your original layout) ----
file(
    GLOB
    CXX_HEADERS
    inc/cxx/*.h
    inc/cxx/*.hpp
)

source_group(
    "Include/cxx"
    FILES
    ${CXX_HEADERS}
)

file(
    GLOB
    CUDA_HEADERS
    inc/cuda/*.cuh
)

source_group(
    "Include/cuda"
    FILES
    ${CUDA_HEADERS}
)

file(
    GLOB
    CXX_SOURCES
    src/cxx/*.cpp
)

source_group(
    "Source/cxx"
    FILES
    ${CXX_SOURCES}
)

file(
    GLOB
    CUDA_SOURCES
    src/cuda/*.cu
)

source_group(
    "Source/cuda"
    FILES
    ${CUDA_SOURCES}
)

# Create executable
add_executable(
    ${PROJECT_NAME}
    ${CXX_HEADERS}
    ${CUDA_HEADERS}
    ${CXX_SOURCES}
    ${CUDA_SOURCES}
)

# CUDA-specific compile options:
# - For MSVC host compilation, keep MSVC-compatible flags
# - For non-MSVC (Linux/macOS), enable -lineinfo and pass -Wall to host via -Xcompiler
if(MSVC)
    # Windows (MSVC) : example nvcc host flag - /X can be used in some setups
    target_compile_options(
        ${PROJECT_NAME}
        PRIVATE
        $<$<COMPILE_LANGUAGE:CUDA>:/X>
    )
else()
    # Non-MSVC: enable line info for better device-source mapping and pass -Wall to host compiler
    target_compile_options(
        ${PROJECT_NAME}
        PRIVATE
        $<$<COMPILE_LANGUAGE:CUDA>:-lineinfo>
        $<$<COMPILE_LANGUAGE:CUDA>:-Xcompiler> $<$<COMPILE_LANGUAGE:CUDA>:-Wall>
    )
endif(MSVC)

# Include directories
target_include_directories(
    ${PROJECT_NAME}
    PRIVATE
    ${CMAKE_SOURCE_DIR}/inc
    ${CMAKE_SOURCE_DIR}/include
    ${CMAKE_SOURCE_DIR}/inc/cxx
    ${CMAKE_SOURCE_DIR}/include/cxx
)

# Link CUDA runtime using modern CMake imported target
target_link_libraries(
    ${PROJECT_NAME}
    PRIVATE
    CUDA::cudart
)

# Output directory for executable
set_target_properties(
    ${PROJECT_NAME}
    PROPERTIES
    # 可执行文件输出路径
    RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin
    # 动态库输出路径
    LIBRARY_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib
    # 静态库输出路径
    ARCHIVE_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/lib
)

# Optional extra message for diagnostics
message(
    STATUS
    "PROJECT ${PROJECT_NAME} CMAKE_CUDA_ARCHITECTURES=${CMAKE_CUDA_ARCHITECTURES}"
)

message(
    STATUS
    "CUDA Toolkit: ${CUDAToolkit_VERSION},\n-- CUDA Compiler: ${CMAKE_CUDA_COMPILER},\n-- CMAKE_CUDA_FLAGS: ${CMAKE_CUDA_FLAGS},\n-- CMAKE_CUDA_ARCHITECTURES=${CMAKE_CUDA_ARCHITECTURES}"
)
