#include "math.h"
#include <cuda_runtime.h>
#include <stdexcept>


// CUDA kernel：向量加法
__global__ void vecAddKernel(const float* A, const float* B, float* C, size_t n) {
    size_t idx = blockIdx.x * blockDim.x + threadIdx.x;
    size_t stride = blockDim.x * gridDim.x;
    for (size_t i = idx; i < n; i += stride) {
        C[i] = A[i] + B[i];
    }
}


void add_vectors(const float* inA, const float* inB, float* out, size_t n) {
if (n == 0) return;


float *d_A = nullptr, *d_B = nullptr, *d_C = nullptr;
size_t bytes = n * sizeof(float);


cudaError_t err;


err = cudaMalloc(&d_A, bytes);
if (err != cudaSuccess) throw std::runtime_error("cudaMalloc failed for A");
err = cudaMalloc(&d_B, bytes);
if (err != cudaSuccess) { cudaFree(d_A); throw std::runtime_error("cudaMalloc failed for B"); }
err = cudaMalloc(&d_C, bytes);
if (err != cudaSuccess) { cudaFree(d_A); cudaFree(d_B); throw std::runtime_error("cudaMalloc failed for C"); }


err = cudaMemcpy(d_A, inA, bytes, cudaMemcpyHostToDevice);
if (err != cudaSuccess) { cudaFree(d_A); cudaFree(d_B); cudaFree(d_C); throw std::runtime_error("cudaMemcpy H2D failed for A"); }
err = cudaMemcpy(d_B, inB, bytes, cudaMemcpyHostToDevice);
if (err != cudaSuccess) { cudaFree(d_A); cudaFree(d_B); cudaFree(d_C); throw std::runtime_error("cudaMemcpy H2D failed for B"); }


int block = 256;
int grid = (n + block - 1) / block;
// 限制 grid 大小，防止过大（根据设备调整）
grid = min(grid, 4096);


vecAddKernel<<<grid, block>>>(d_A, d_B, d_C, n);
err = cudaGetLastError();
if (err != cudaSuccess) { cudaFree(d_A); cudaFree(d_B); cudaFree(d_C); throw std::runtime_error("Kernel launch failed"); }


err = cudaMemcpy(out, d_C, bytes, cudaMemcpyDeviceToHost);
if (err != cudaSuccess) { cudaFree(d_A); cudaFree(d_B); cudaFree(d_C); throw std::runtime_error("cudaMemcpy D2H failed for C"); }


cudaFree(d_A);
cudaFree(d_B);
cudaFree(d_C);
}


#include <vector>


std::vector<float> add_vectors_host(const std::vector<float>& a, const std::vector<float>& b) {
if (a.size() != b.size()) throw std::runtime_error("input vectors must have same size");
std::vector<float> out(a.size());
add_vectors(a.data(), b.data(), out.data(), a.size());
return out;
}