typedef int T; int printf(const char *, ...);
int main(void) { int P = 3; int r = P; { typedef struct { char c[2]; } P; P q = {"x"}; r += (int)sizeof(P) + (int)_Alignof(P); P *z = &q; r += (int)sizeof(P[2]) + (int)sizeof(P *) + ((P *)z)->c[1]; { int P = 4; r += P; } } int T = 5; { typedef char T; T c = 'a'; r += sizeof(T) + c; } r += T + sizeof(T); printf("%d\n", r + P); return 0; }
