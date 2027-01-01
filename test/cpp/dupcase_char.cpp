int f(char c) { switch (c) { case 'a': return 1; case 'a': return 2; } return 0; }
int main() { return f('b'); }
