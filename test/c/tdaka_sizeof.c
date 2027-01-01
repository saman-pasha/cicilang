struct S;
typedef struct S SS;
int f(SS s);
SS g(void);
int main(void) {
  return (int)sizeof(SS);
}
