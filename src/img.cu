#include "cungus/img.h"

#define CHANNELS 3
#define BOX_BLUR_KERNEL_RADIUS 1

__global__ static void grayscale_kernel(unsigned char *p_out, unsigned char *p_in, int w, int h)
{
  // blockDim.x goes along the column of the matrix
  int col = blockDim.x * blockIdx.x + threadIdx.x;

  // blockDim.x goes along the row of the matrix
  int row = blockDim.y * blockIdx.y + threadIdx.y;

  // the memory layout is flipped w.r.t the CUDA dimension variables

  if (col < w && row < h) {
    int out_idx = row * w + col;
    int in_idx = CHANNELS * out_idx;

    unsigned char r = p_in[in_idx];
    unsigned char g = p_in[in_idx + 1];
    unsigned char b = p_in[in_idx + 2];

    p_out[out_idx] = 0.21f * r + 0.71 * g + 0.07 * b;
  }
}

void grayscale(unsigned char *p_out, unsigned char p_in, int width, int height) {}
