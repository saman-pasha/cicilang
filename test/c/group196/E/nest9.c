/* a nested label past a return reaches the end, and a statement past a break that holds one is reached */
int f(int x) { switch (x) { default: return 1; { case 2: x++; } }
}
int g(int x) { switch (x) { case 1: x = 2; break; { case 2: x = x++; } } return x; }
int main(void) { return f(1) + g(1); }
