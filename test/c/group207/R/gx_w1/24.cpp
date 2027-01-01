struct P { int a; }; struct Q { int b; };
int main() { Q i;
 P &x = i;
 const P &y = i;
 P &&z = i;
 P v = i; }
