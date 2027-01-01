int f(int n) {
a: while (n) {
     int k = ({ int j = 3; b: for (;;) { if (j) break a; else break b; } j; });
     do { continue a; } while (k);
   }
   while (n) { if (n) break a; }
   return n;
}
int g(int n) { while (n) { continue a; } return n; }
