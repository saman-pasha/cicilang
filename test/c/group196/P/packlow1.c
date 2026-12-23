/* structs that C aligns below their members and whose offsets are natural ones: their size, their arrays, a member read at an odd address */
#include <stdio.h>
#include <string.h>
struct __attribute__((packed, aligned(2))) Q { long a; char z; };
struct __attribute__((packed)) L { long x; };
struct __attribute__((packed, aligned(4))) T { double d[2]; short s; };
struct N { char c; struct Q q[2]; };
struct Q arr[3] = { { 1, 'a' }, { 2, 'b' }, { 3, 'c' } };
static long get(const void *p) { return ((const struct L *) p)->x; }
int main(void) {
    struct Q copy[3]; memcpy(copy, arr, sizeof arr); struct Q *p = copy; p++;
    printf("%zu %zu %td %ld %c %ld %c\n", sizeof(struct Q), sizeof arr, (char *) &arr[2] - (char *) arr, p->a, p->z, copy[2].a, copy[2].z);
    struct T t[2] = { { { 1, 2 }, 3 }, { { 4, 5 }, 6 } }; char raw[sizeof t]; memcpy(raw, t, sizeof t); struct T u; memcpy(&u, raw + sizeof(struct T), sizeof u); printf("%zu %g %d\n", sizeof(struct T), u.d[1], u.s);
    struct N n = { 'n', { { 7, 'x' }, { 8, 'y' } } }, m = n; printf("%zu %ld %c %zu\n", sizeof n, m.q[1].a, m.q[1].z, __builtin_offsetof(struct N, q[1]));
    char b[20] = { 0 }; b[3] = 5; b[4] = 1; printf("%ld\n", get(b + 3));
    return 0;
}
