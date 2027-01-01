namespace n { int e[2][2] = { }; }
int main() { int & e = n::e[0][1]; }
