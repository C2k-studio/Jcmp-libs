# `<quat>` — rotations in 3D (quaternions)

Version 0.9.187 · source: [`libs/quat.j`](../libs/quat.j) · license MPL-2.0

## Install and use

```
jex install quat        # fetch it (once)
jex list          # every library; a * marks the ones installed
jex remove quat         # take it away
```

In your program:

```
#import <quat>
```

Build: `jexcmp program.jex -o program`

A quaternion turns a vector about an axis without the problems of angles.

## About (the header of the library)

```
quat: a rotation in 3D as four numbers (a quaternion x, y, z, w). #import <math>   using math::quat;
quat q = quat::from_axis_angle(vec3::make(0.0, 1.0, 0.0), Math::pi() / 2.0);   (a quarter turn about the y axis)
vec3 v = q.rotate(vec3::make(1.0, 0.0, 0.0));         q * r  turns by r first, then by q
```

## Example

File `examples/quat.jex`; build and run it:

```
jexcmp examples/quat.jex -o quat && ./quat
```

```jex
#import <stdlib>
#import <math>
using math::quat;
using math::vector;
void main() {
    quat q = quat::from_axis_angle(vec3::make(0.0, 0.0, 1.0), Math::pi() / 2.0);   // a quarter turn about the z axis
    vec3 v = q.rotate(vec3::make(1.0, 0.0, 0.0));
    cout << Math::round(v.x) << " " << Math::round(v.y) << " " << Math::round(v.z) << "\n";
}
```

What it prints:

```
0.000000 1.000000 0.000000
```

## Reference

`Type::name(...)` is a static function (it belongs to the type); `x.name(...)` works on a value of the type.

### struct `quat`

quat: a rotation in 3D as four numbers (a quaternion x, y, z, w). #import <math>   using math::quat; quat q = quat::from_axis_angle(vec3::make(0.0, 1.0, 0.0), Math::pi() / 2.0);   (a quarter turn about the y axis) vec3 v = q.rotate(vec3::make(1.0, 0.0, 0.0));         q * r  turns by r first, then by q

| field | type | what it is |
|---|---|---|
| `x` | `double` |  |
| `y` | `double` |  |
| `z` | `double` |  |
| `w` | `double` |  |

| call | gives | what it does |
|---|---|---|
| `quat::make(double x, double y, double z, double w)` | `quat` | a quaternion from x, y, z, w |
| `quat::identity()` | `quat` | no rotation |
| `quat::from_axis_angle(vec3 axis, double angle)` | `quat` | a turn of `angle` radians about an axis (a vec3) |
| `x.conj()` | `quat` | the opposite turn (for a unit quaternion) |
| `x.dot(quat o)` | `double` | the dot product of two quaternions |
| `x.length()` | `double` | the length |
| `x.normalize()` | `quat` | length 1 (a rotation must be normalized) |
| `x.rotate(vec3 v)` | `vec3` | turn a vec3 |
| `x.slerp(quat o, double t)` | `quat` | a smooth mix between two rotations (t from 0 to 1) |

## See also

[All libraries](README.md) · the language: [Jexcmp](https://github.com/J2k-studio/Jexcmp)
