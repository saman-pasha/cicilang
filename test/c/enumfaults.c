int f(void);
enum { A = sizeof(int[(1, 2)]), B = f(), C = A + 1, D = 7 % 0, E };
enum { X = 3 / (1 - 1), Z = sizeof(int[(5, 6)]) };
enum named { Y = f() };
enum { P = f(), Q = 5, R = Q * 2, S = f(), T = R + Q };
int main(void) { return 0; }
