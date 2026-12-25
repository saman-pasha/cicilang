#include <cstdlib>
#include <new>
struct S { int a[4]; }; typedef S T1; namespace N { struct Q { long l[2]; }; }
void h(void *); 
S *g2() { return (S *)std::malloc(sizeof(S *)); }
using P = S *; P g3() { return P(malloc(3)); }
char *g4() { return (char *)malloc(0); }
T1 *g5() { return static_cast<T1 *>(std::malloc(4)); }
N::Q *g6() { return reinterpret_cast<N::Q *>(malloc(8)); }
S *g7() { return (S *)std::calloc(1, 8); }
template <class T> T *mk() { return (T *)malloc(8); } void g() { free(mk<int>()); free(mk<S>()); }
S *g8() { S *k = (S *)malloc(sizeof(int)); return k; }
