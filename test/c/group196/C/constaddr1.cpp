// addresses of static storage as constants, and what the run time makes: references, a thread's objects (1.6.196)
extern "C" int printf(const char *, ...);
struct P { int x, y; int a[3]; }; struct C { int v; constexpr C(int k) : v(k) {} };
static char tag[] = "GET"; char *t2 = tag, *t3 = tag + 1, *t4 = &tag[2]; int grid[2][3] = {{1, 2, 3}, {4, 5, 6}}; int *pg = &grid[1][0], *pg2 = grid[1], (*row)[3] = grid, (*row2)[3] = &grid[1];
P p = {1, 2, {3, 4, 5}}; int *py = &p.y, *pa = &p.a[1], *pa2 = p.a; thread_local int tl[2] = {7, 8}; int *ptl = tl, *ptl2 = &tl[1]; int copied = grid[1][1] + tag[0]; int &rf = grid[0][2]; int *prf = &rf;
const char *const names[] = {tag, "x"}; const int *cps[] = {grid[0], &grid[1][2]}; extern int ext[]; int *pe = ext, *pe1 = &ext[1]; int ext[] = {9, 10};
int main() { t2[0] = 'S'; printf("%s %s %s %d %d %d %d\n", t2, t3, t4, *pg, *pg2, row[1][2], (*row2)[1]); printf("%d %d %d %d %d %d %d %d\n", *py, *pa, *pa2, *ptl, *ptl2, copied, *prf, rf); printf("%s %d %d %d %d\n", names[0], *cps[0], *cps[1], *pe, *pe1); }
