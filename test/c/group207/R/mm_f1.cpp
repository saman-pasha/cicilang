struct bag { int k; friend int peek(const bag &b) { return b.k; } };
int main() { bag a{1}; return peek(a); }
