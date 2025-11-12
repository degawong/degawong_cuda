#pragma once


#include <vector>


// 在主机端调用的接口：将两个向量相加（元素级），结果写入 out
// 要求：inA、inB、out 长度相同
// void add_vectors(const float* inA, const float* inB, float* out, size_t n);


// 主机辅助：更方便的 std::vector 接口
std::vector<float> add_vectors_host(const std::vector<float>& a, const std::vector<float>& b);