static int
add (a, b)
     int a;
     int b;
{
  return a + b;
}
int
main (argc, argv)
     int argc;
     char **argv;
{
  int unused = 3 == 3 & argc;
  return add (1, 2);
}
