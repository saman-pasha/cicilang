namespace n { int v = 1; int * p = & v; }
int main() { int & p = * n::p; }
