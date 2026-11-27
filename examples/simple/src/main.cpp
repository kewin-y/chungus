#include "cungus/math.h"
#include "cstdlib"

#define N 100000

int main()
{

  float *a = (float *)malloc(N * sizeof(float));
  float *b = (float *)malloc(N * sizeof(float));
  float *c = (float *)malloc(N * sizeof(float));

  for (int i = 0; i < N; i++) {
    a[i] = i + 1;
    b[i] = i;
  }

  naive_vector_add(a, b, c, N);

  free(a);
  free(b);
  free(c);
}
