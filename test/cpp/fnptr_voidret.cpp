void *v = 0;
void (*f())() { return v; }
int main() { return f() ? 0 : 1; }
