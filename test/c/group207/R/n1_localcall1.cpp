int f(int a) { return a; } int main() { int f = 3; { int f(int); } f(3); return 0; }
