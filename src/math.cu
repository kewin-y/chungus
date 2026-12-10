#include <cuda.h>
#include <math.h>
#include <cungus/math.h>

void naive_vector_add(float *A_h, float *B_h, float *C_h, int n)
{
  for (int i = 0; i < n; i++) {
    C_h[i] = A_h[i] + B_h[i];
  }
}

static __global__ void vector_add_kernel(float *A, float *B, float *C, int n)
{
  int i = threadIdx.x + blockDim.x *  blockIdx.x;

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
