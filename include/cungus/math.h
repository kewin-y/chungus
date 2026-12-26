#ifndef MATH_H
#define MATH_H

void naive_vector_add(float *A, float *B, float *C, int n);
void vector_add(float *A, float *B, float *C, int n);

void mm_row(float *M_h, float *N_h, float *P_h, int w);
void mm_col(float *M_h, float *N_h, float *P_h, int w);

// a b c
// e f g
// h i j

#endif
