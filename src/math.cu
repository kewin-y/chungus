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

  float *a_d, *b_d, *out_d;

  cudaMalloc((void **)a_d, sz);
  cudaMalloc((void **)b_d, sz);
  cudaMalloc((void **)out_d, sz);

  cudaMemcpy(a_h, a_d, sz, cudaMemcpyHostToDevice);
  cudaMemcpy(b_h, b_d, sz, cudaMemcpyHostToDevice);

  // Call the kernel
  // For-loop is replaced with the excecution of many threads
  vector_add_kernel<<<std::ceil(n / 256.0), 256>>>(a_h, b_h, out_h, n);

  // Copy device memory back to host
  cudaMemcpy(out_h, out_d, sz, cudaMemcpyDeviceToHost);

  // Free device data
  cudaFree(a_d);
  cudaFree(b_d);
  cudaFree(out_d);
}
