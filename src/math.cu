#include "cungus/math.h"
#include <cuda.h>
#include <math.h>

void naive_vector_add(float *A_h, float *B_h, float *C_h, int n)
{
  for (int i = 0; i < n; i++) {
    C_h[i] = A_h[i] + B_h[i];
  }
}

static __global__ void vector_add_kernel(float *A, float *B, float *C, int n)
{
  int i = threadIdx.x + blockDim.x * blockIdx.x;

  if (i < n) {
    C[i] = A[i] + B[i];
  }
}

void vector_add(float *A_h, float *B_h, float *C_h, int n)
{
  size_t sz = n * sizeof(float);

  float *A_d, *B_d, *C_d;

  cudaMalloc((void **)&A_d, sz);
  cudaMalloc((void **)&B_d, sz);
  cudaMalloc((void **)&C_d, sz);

  cudaMemcpy(A_d, A_h, sz, cudaMemcpyHostToDevice);
  cudaMemcpy(B_d, B_h, sz, cudaMemcpyHostToDevice);

  // Call the kernel
  // For-loop is replaced with the excecution of many threads
  vector_add_kernel<<<std::ceil(n / 256.0), 256>>>(A_d, B_d, C_d, n);

  // Copy device memory back to host
  cudaMemcpy(C_h, C_d, sz, cudaMemcpyDeviceToHost);

  // Free device data
  cudaFree(A_d);
  cudaFree(B_d);
  cudaFree(C_d);
}

// Chapter 3 Exercise a.
static __global__ void mm_row_kernel(float *M, float *N, float *P, int w)
{
  int row = blockIdx.y * blockDim.y + threadIdx.y;

  if (row < w) {
    for (int col = 0; col < w; ++col) {
      float out = 0;

      for (int k = 0; k < w; ++k) {
        out += M[row * w + k] * N[k * w + col];
      }

      P[row * w + col] = out;
    }
  }
}

void mm_row(float *N_h, float *M_h, float *P_h, int w)
{
  size_t sz = w * w * sizeof(float);

  float *M_d, *N_d, *P_d;

  cudaMalloc((void **)&M_d, sz);
  cudaMalloc((void **)&N_d, sz);
  cudaMalloc((void **)&P_d, sz);

  cudaMemcpy(M_d, M_h, sz, cudaMemcpyHostToDevice);
  cudaMemcpy(N_d, N_h, sz, cudaMemcpyHostToDevice);

  dim3 gridDim(1, std::ceil(w / 256.0));
  dim3 blockDim(1, 256);

  mm_row_kernel<<<gridDim, blockDim>>>(M_d, N_d, P_d, w);

  cudaMemcpy(N_h, N_d, sz, cudaMemcpyDeviceToHost);

  cudaFree(M_d);
  cudaFree(N_d);
  cudaFree(P_d);
}

// chapter 3 exercise b
static __global__ void mm_col_kernel(float *N, float *M, float *P, int w)
{
  int col = blockIdx.x * blockDim.x + threadIdx.x;

  if (col < w) {
    for (int row = 0; row < w; row++) {
      float out = 0;

      for (int k = 0; k < w; k++) {
        out += M[row * w + k] * N[k * w + col];
      }

      P[row * w + col] = out;
    }
  }
}

void mm_col(float *N_h, float *M_h, float *P_h, int w)
{
  size_t sz = w * w * sizeof(float);

  float *N_d, *M_d, *P_d;

  cudaMalloc((void **)&N_d, sz);
  cudaMalloc((void **)&M_d, sz);
  cudaMalloc((void **)&P_d, sz);

  cudaMemcpy(N_d, N_h, sz, cudaMemcpyHostToDevice);
  cudaMemcpy(M_d, M_h, sz, cudaMemcpyHostToDevice);

  // Kernel call
  dim3 gridDim(std::ceil(w / 256.0));
  dim3 blockDim(256);

  cudaMemcpy(N_h, N_d, sz, cudaMemcpyDeviceToHost);

  cudaFree(M_d);
  cudaFree(N_d);
  cudaFree(P_d);

  return;
}
