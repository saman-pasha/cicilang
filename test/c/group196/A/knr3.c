int
nor (a)
     int a;
{
  int x;
  if (a & 1 == 2) x = 2;
  if (x) return 1;
}
int
ok (a, b)
     int a;
     int b;
{
  if (a == 1 & b) return 2;
  return b;
}
