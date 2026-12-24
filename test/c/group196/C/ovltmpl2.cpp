/* cicilang 1.6.214: ... one template beside two overloads, and a class's value converted for one of them */
extern "C" int printf(const char *, ...);
int over(int) { return 1; } int over(const char *) { return 4; } template<class T> int over(T *) { return 5; }
struct Conv { int v; operator int() const { return v; } };
int main() { int k = 0; int *ip = &k; printf("%d %d %d %d %d\n", over(&k), over(3), over("s"), over(ip), over(Conv{ 3 })); return 0; }
