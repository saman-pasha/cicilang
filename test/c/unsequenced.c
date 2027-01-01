// clang's -Wunsequenced, C's rules: a modification beside another modification or an access of one object, with no
// sequence point between them
int f(int, int); int f1(int); int g(void);
int a[8]; struct S { int x; } s; int *p;
int gl = 0;
void t(int i, int j, int k) {
  i = i++;
  i = ++i;
  i = i + 1;
  a[i] = i++;
  j = i++ + i++;
  j = f(i++, i);
  j = f(i++, i++);
  j = i++ && i++;
  j = i++ ? i++ : i--;
  j = (i++, i++);
  i += i++;
  j = a[i++] + a[i];
  *p++ = *p;
  s.x = s.x++;
  j = (i = 1) + (i = 2);
  j = i + (i = 2);
  j = (j = i++) + i;
  i = (i += 1);
  j = f(i, i = 3);
  j = (i++ + j) + (j++ + i);
  j = i++
      + i++;
  if (i++ + i++) return;
  while (i-- - i--) { }
  for (j = i++ + i++; j < i++ * i++; i = i++) { }
  do { } while (k++ + k++);
  switch (k++ - k++) { default: break; }
  { int n = i++ + i++; int m[2] = { j++, j++ }; (void)n; (void)m; }
  // after a sequenced part's end its modification is a value's: a use and a modification beside the whole part
  j = (i++, j) + i;
  j = (i++, j) + i++;
  j = (i++ && j) + i;
  j = (i++ ? j : k) + i;
  j = f1(i++) + i;
  j = f1(i++) + i++;
  j = i + f1(i++);
  j = (i++, j) + (i++, k);
  j = f1(i++) + f1(i++);
  j = (k++, i++ + i);
  j = (0, i++ + i++);
  j = i++ + (j++, i);
  j = (i = 0, i) + i;
  j = (j ? i++ : i--) + i;
  j = (1 ? i++ : 0) + i;
  j = (0 ? 0 : i++) + i;
  j = (1 ? (j, i++) : i++) + i++;
  j = (0 ? i++ : (k, i--)) + i--;
  j = (1 && i++) + i;
  j = (0 || i++) + i;
  j = (1 && (i++ + i++));
  j = (0 || (i++ + i++));
  j = s.x + (s = s, 0);
  j = (&s)->x + i++ + i;
  j = s.x++ + i++ + i;
  // ... and what a sequenced part hides: the assignment's own object, a call's argument
  j = f1(j++);
  j = f1(j++) + 1;
  j = f(k++, 0) + (k, 1);
  k = f(k++, 0);
  i = (i++, 3);
  i = (j && i++);
  i = (j ? i++ : i--);
  i = i++ ? 1 : 2;
  i = (i++ ? j : k);
  // what the walk does not evaluate, and what clang's CFG does not reach
  j = (0 && (i++ + i++)) + (i++ + i++);
  j = (1 || (k++ + k++)) + (k++ + k++);
  j = i * 0 ? (k = k++) : 0;
  j = i | 1 ? 0 : (k = k++);
  j = i * 0 ? (k = k++) : (i = i++);
  j = i | 1 ? (i = i++) : (k = k++);
  // ... and what it knows not: a bit operation that can give the literal, two comparisons that a value fits, a logical
  // operator whose known right operand decides nothing
  j = ((i & 12) == 4) && (k = k++);
  j = ((i | 4) == 12) && (k = k++);
  j = ((i & 12) != 4) || (k = k++);
  j = (i > 1 && i < 5) && (k = k++);
  j = (i == 1 || i == 2) || (k = k++);
  j = (i < 1 && i > 5) && (k = k++);
  j = (i <= 1 || i >= 1) || (k = k++);
  j = (i > 2147483646 && i < 0) && (k = k++);
  j = (i && 1) || (k = k++);
  j = (i || 0) && (k = k++);
  j = (i && 0) && (k = k++);
  j = (i || 1) || (k = k++);
  if ((i && 1) || j) { } else { k = k++; }
  j = ((i && 1) || j) ? 0 : (k = k++);
  if ((i || 0) && j) { k = k++; }
  if ((i && 0) || j) { k = k++; } else { k = k--; }
  j = 0 && (i++ + i++);
  j = 1 ? i++ : (i++ + i++);
  j = (i, 1) || (k = k++);
  j = (i | 1) || (k = k++);
  j = (i & 0) && (k = k++);
  j = i * 0 && (k = k++);
  j = ((i & 2) == 1) && (k = k++);
  j = ((i < j) == 2) && (k = k++);
  j = (2 > (i == j)) || (k = k++);
  j = (i > 3 && i < 2) && (k = k++);
  j = (i != 1 || i != 2) || (k = k++);
  j = (!i && i) && (k = k++);
  j = ((i || 1) || k++) + (k = k++);
  j = ((i ? 0 : 0) && k++) + (k = k++);
  j = (i ^ 1) || (k = k++);
  j = ((2 - 1) | i) || (k = k++);
  if (i * 0) { k = k++; }
  if (1 | i) { } else { k = k++; }
  while (0 & i) { k = k++; }
  gl = gl++ + f1(gl);
  j = (int){ k++ } + k;
  j = __builtin_constant_p(i++) + i;
  j = __builtin_expect(i++, i);
  return;
  j = i++ + i++;
}
int h(int i) { int k = i++ + i++; return k + (gl++ + gl++); }
