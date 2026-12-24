struct Inc; struct A { int a; };
int main() { Inc *in = 0; A *a = 0; a = in; in = a; A *c = in; }
