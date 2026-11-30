# package foundation/dimensions {#package-foundationdimensions}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[foundation/dimensions] --o|include| A2[foundation/unsafe_defs]
    A1 --o|use| A3[foundation/3d-engine]
    A1 --o|use| A4[foundation/bbox-engine]
    A1 --o|use| A5[foundation/type-engine]
```

Dimension line library.

This file is part of the 'OpenSCAD Foundation Library' (OFL) project.

Copyright © 2021, Giampiero Gabbiani <giampiero@gabbiani.org>

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Variables {#Variables}

---

### variable FL_DIM_NS {#variable-FL_DIM_NS}

__Default:__

    "dim"

prefix used for namespacing

## Functions {#Functions}

---

### function fl_Dimension {#function-fl_Dimension}

__Syntax:__

```text
fl_Dimension(value,label)
```

Constructor for single dimension lines.


__Parameters:__

__value__  
mandatory value

__label__  
mandatory label string


---

### function fl_DimensionPack {#function-fl_DimensionPack}

__Syntax:__

```text
fl_DimensionPack(dimension_list)
```

Constructor for a strip of dimension lines indexed by their labels. Each
element can be later retrieved by using the standard [fl_property()](core.md#function-fl_property) getter on
the strip itself, like in the following code:

    strip = fl_DimensionPack([
              fl_Dimension(20,"Height"),
              fl_Dimension(10,"Width")],
              ...
            );
    ...
    fl_dimension(fl_property(strip,"Height"),...);
    fl_dimension(fl_property(strip,"Width"),...);


---

### function fl_dim_label {#function-fl_dim_label}

__Syntax:__

```text
fl_dim_label(type,value)
```

helper dimension line label

---

### function fl_dim_value {#function-fl_dim_value}

__Syntax:__

```text
fl_dim_value(type,value)
```

helper dimension line value

## Modules {#Modules}

---

### module fl_dimension {#module-fl_dimension}

__Syntax:__

    fl_dimension(verbs=FL_ADD,geometry,align,distr,gap,line_width,object,view,mode)

Dimension lines for an object view. Nested dimension lines inherit their
defaults from the context set by the enclosing ones.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name        | Context   | Description                                                 |
| ----------- | --------- | ----------------------------------------------------------- |
| $dim_align  | Parameter | fallback for «align»                                        |
| $dim_distr  | Parameter | fallback for «distr»                                        |
| $dim_gap    | Parameter | fallback for «gap» (1 when undef)                           |
| $dim_level  | Parameter | enclosing dimension line stacking level                     |
| $dim_mode   | Parameter | fallback for «mode» ("full" when undef)                     |
| $dim_object | Parameter | fallback for «object»                                       |
| $dim_spread | Parameter | fallback distribution direction in 2D space                 |
| $dim_view   | Parameter | fallback for «view»                                         |
| $dim_width  | Parameter | fallback for «line_width»                                   |
| $dim_align  | Children  | current alignment                                           |
| $dim_distr  | Children  | distribution direction, equal to the «distr» parameter      |
| $dim_gap    | Children  | gap between stacked dimension lines                         |
| $dim_label  | Children  | current dimension line label                                |
| $dim_level  | Children  | current dimension line stacking level (always positive)     |
| $dim_mode   | Children  | current mode                                                |
| $dim_object | Children  | bounded object                                              |
| $dim_spread | Children  | distribution direction in 2D space (always X or Y axis)     |
| $dim_value  | Children  | current value                                               |
| $dim_verb   | Children  | current verb                                                |
| $dim_view   | Children  | dimension line bounded view                                 |
| $dim_width  | Children  | current line width                                          |
|             | Children  | see [fl_vmanage{}](3d-engine.md#module-fl_vmanage) Children context                           |


__Parameters:__

__verbs__  
supported verbs: FL_ADD, FL_BBOX

__geometry__  
dimension geometry object as returned by [fl_Dimension()](#function-fl_Dimension)

__align__  
Position of the measure line with respect to its distribute direction:

| value                  | description                                   |
| ---------------------  | --------------------------------------------- |
| "centered"             | default value                                 |
| "positive"             | aligned in the positive half of the view plane|
| "negative"             | aligned in the negative half of the view plane|
| «scalar signed value»  | position of the start of the measurement line on the normal to its distribution direction |


__distr__  
Distribution direction of stacked dimension lines:

| value  | description         |
| -----  | ------------------- |
| "h+"   | horizontal positive |
| "h-"   | horizontal negative |
| "v+"   | vertical positive   |
| "v-"   | vertical negative   |


__gap__  
fixed gap between stacked dimension lines

__line_width__  
dimension line thickness

__object__  
The object to which the dimension line is attached.

__view__  
Name of the projection plane view:

| value    | projection plane  |
| -----    | ------------------|
| "right"  | XZ                |
| "top"    | XY                |
| "bottom" | YX                |
| "left"   | ZY                |
| "front"  | XZ                |
| "back"   | ZX                |


__mode__  
Dimension line mode:

| value    | projection plane                                                  |
| -----    | ----------------------------------------------------------------- |
| "silent" | no text is shown                                                  |
| "label"  | dimension label is shown                                          |
| "value"  | dimension value is shown                                          |
| "full"   | dimension will show a full text in the format label=value         |
|  undef   | value is inherited from $dim_mode if any, set to "full" otherwise |



