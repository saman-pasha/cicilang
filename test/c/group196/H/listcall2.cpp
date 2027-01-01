/* the braced list's item a call's value, over <vector.pl> and a typedef's record, a nested one, an array of them */
#include <stdio.h>
#include <vector.pl>
typedef struct { vector<int> a; int n; } pair2;
typedef struct { pair2 p; int k; } deep;
static vector<int> make(int n) { vector<int> v; push(v, n); return v; }
int main(void) { pair2 p = { make(1), 2 }; deep d = { { make(3), 4 }, 5 }; pair2 a[2] = { { make(6), 7 }, { make(8), 9 } }; printf("%d %d %d %d\n", p.a[0], d.p.a[0], a[0].a[0], a[1].a[0]); return 0; }
