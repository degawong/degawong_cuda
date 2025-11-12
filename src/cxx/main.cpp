#include <iostream>
#include <vector>
#include <chrono>
#include "math.h"


int main() {
size_t n = 1 << 20; // 1M elements
std::vector<float> A(n), B(n);
for (size_t i = 0; i < n; ++i) {
A[i] = static_cast<float>(i);
B[i] = 1.0f;
}


auto t0 = std::chrono::high_resolution_clock::now();
std::vector<float> C = add_vectors_host(A, B);
auto t1 = std::chrono::high_resolution_clock::now();


std::chrono::duration<double, std::milli> ms = t1 - t0;
std::cout << "Computed " << n << " elements in " << ms.count() << " ms\n";


// 简单验证
bool ok = true;
for (size_t i = 0; i < 10; ++i) {
if (C[i] != A[i] + B[i]) { ok = false; break; }
}
std::cout << (ok ? "Result OK" : "Result MISMATCH") << "\n";


// 打印前 5 个元素
for (size_t i = 0; i < 5; ++i) std::cout << C[i] << " ";
std::cout << "\n";


return 0;
}