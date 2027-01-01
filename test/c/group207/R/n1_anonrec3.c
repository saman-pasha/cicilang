struct { int a; } f(void); struct { int a; } g(void);
struct { int a; } x; struct { int a; } y;
struct { int a; } *px = &x;
int h(int c) { return (c ? x : y).a; }
int k(void) { return &x == &y; }
int main(void) { return 0; }
