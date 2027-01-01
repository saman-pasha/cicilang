extern "C" int printf(const char *, ...);
int id = 100; double arr[3] = {1, 2, 3}; extern int later;
int f(int id) { { extern int id; id++; return id; } }
int main() { int id = 1; { extern int id; id += 5; printf("%d\n", id); { int id = 3; printf("%d\n", id); } } printf("%d %d\n", id, f(7)); { char arr = 'c'; { extern double arr[3]; printf("%g %d\n", arr[1], (int) sizeof arr); } printf("%c\n", arr); } int later = 2; { extern int later; printf("%d\n", later); } }
int later = 55;
