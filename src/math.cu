#include <cuda.h>
#include <cungus/math.h>

void naive_vector_add(float *a_h, float *b_h, float *out_h, int n)
{
  for (int i = 0; i < n; i++) {
    out_h[i] = a_h[i] + b_h[i];
  }
}

void vector_add(float *a_h, float *b_h, float *out_h, int n)
{
  size_t sz = n * sizeof(float);

  float *a_d, *b_d, *out_d;

  cudaMalloc((void **)a_d, sz);
  cudaMalloc((void **)b_d, sz);
  cudaMalloc((void **)out_d, sz);

  // Call the kernel
  cudaMemcpy(out_h, out_d, sz, cudaMemcpyDeviceToHost);

  // Free device data
  cudaFree(a_d);
  cudaFree(b_d);
  cudaFree(out_d);
}
