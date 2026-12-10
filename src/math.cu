#include <cuda.h>
#include <math.h>
#include <cungus/math.h>

void naive_vector_add(float *a_h, float *b_h, float *out_h, int n)
{
  for (int i = 0; i < n; i++) {
    out_h[i] = a_h[i] + b_h[i];
  }
}

static __global__ void vector_add_kernel(float *a, float *b, float *c, int n)
{
  int i = threadIdx.x + blockDim.x *  blockIdx.x;

  if (i < n) {
    c[i] = a[i] + b[i];
  }
}

void vector_add(float *a_h, float *b_h, float *out_h, int n)
{
  size_t sz = n * sizeof(float);

  float *A_d, *B_d, *C_d;

  cudaMalloc((void **)&A_d, sz);
  cudaMalloc((void **)&B_d, sz);
  cudaMalloc((void **)&C_d, sz);

  cudaMemcpy(A_d, a_h, sz, cudaMemcpyHostToDevice);
  cudaMemcpy(B_d, b_h, sz, cudaMemcpyHostToDevice);

  // Call the kernel
  // For-loop is replaced with the excecution of many threads
  vector_add_kernel<<<std::ceil(n / 256.0), 256>>>(A_d, B_d, C_d, n);

  // Copy device memory back to host
  cudaMemcpy(out_h, C_d, sz, cudaMemcpyDeviceToHost);

  // Free device data
  cudaFree(A_d);
  cudaFree(B_d);
  cudaFree(C_d);
}
