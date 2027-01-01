namespace n { int v = 1; int * h = & v; }
int main() { int & h = * n::h; }
