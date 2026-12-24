int main() { double R = 0.5; auto l = [] { enum M : short { R = 3 }; M r = R; return (int) sizeof(r) + r; }; }
