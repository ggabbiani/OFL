# package foundation/connect

## Dependencies

```mermaid
graph LR
    A1[foundation/connect] --o|include| A2[foundation/util]
```

utility toolkit for connecting objects

Copyright © 2021, Giampiero Gabbiani (giampiero@gabbiani.org)

SPDX-License-Identifier: [GPL-3.0-or-later](https://spdx.org/licenses/GPL-3.0-or-later.html)


## Functions

---

### function conn_Plug

__Syntax:__

```text
conn_Plug(id,ox,oy,pos,size=2.54,octant,direction=[+FL_Z,0])
```

constructors

TODO: a more convenient way for positioning is the one used for holes.


---

### function conn_Socket

__Syntax:__

```text
conn_Socket(id,ox,oy,pos,size=2.54,octant,direction=[+FL_Z,0])
```

---

### function fl_conn_clone

__Syntax:__

```text
fl_conn_clone(original,type,id,ox,oy,pos,size,octant,direction,M=I)
```

returns a copy of the given connection with eventual rewriting of attributes

__Parameters:__

__original__  
MANDATORY original connection to be cloned

__type__  
OPTIONAL new connection type ("socket" or "plug")

__id__  
OPTIONAL new connection id

__ox__  
OPTIONAL new orientation X

__oy__  
OPTIONAL new orientation Y

__pos__  
OPTIONAL new position

__size__  
OPTIONAL new size

__octant__  
OPTIONAL label octant

__direction__  
OPTIONAL label [direction,rotation]

__M__  
OPTIONAL transformation matrix for position transformation


---

### function fl_conn_id

__Syntax:__

```text
fl_conn_id(type,value)
```

---

### function fl_conn_import

__Syntax:__

```text
fl_conn_import(conns,M)
```

massive connection clone eventually transformed

---

### function fl_conn_ldir

__Syntax:__

```text
fl_conn_ldir(type,value)
```

---

### function fl_conn_loct

__Syntax:__

```text
fl_conn_loct(type,value)
```

---

### function fl_conn_ox

__Syntax:__

```text
fl_conn_ox(type,value)
```

---

### function fl_conn_oy

__Syntax:__

```text
fl_conn_oy(type,value)
```

---

### function fl_conn_pos

__Syntax:__

```text
fl_conn_pos(type,value)
```

---

### function fl_conn_size

__Syntax:__

```text
fl_conn_size(type,value)
```

---

### function fl_conn_type

__Syntax:__

```text
fl_conn_type(type,value)
```

---

### function fl_connect

__Syntax:__

```text
fl_connect(son,parent,octant,direction)
```

Returns the transformation matrix moving child shape to its parent
coherently with their respective connection geometries.
Child can be thought as a mobile socket/plug jointing a fixed plug/socket
(the parent).

The transformations applied to children are:

1. move children connector to origin
2. align children axes to parent connector axes
3. move children connector to parent connector position

TODO: symbol orientation is managed by passing x and y plane while
calculating z consequently. It should be managed through the couple
[director,rotor] instead.


__Parameters:__

__son__  
child to be moved, either a connector or a list [child object,connector number]

__parent__  
fixed parent, either a connector or a list [parent object,connector number]

__octant__  
parent octant

__direction__  
parent direction


## Modules

---

### module fl_conn_Context

__Syntax:__

    fl_conn_Context(connector,ordinal)

Prepares context for children() connectors

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name        | Context  | Description                |
| ----------- | -------- | -------------------------- |
| $conn_i     | Children | OPTIONAL connection number |
| $conn_ox    | Children | X axis                  |
| $conn_oy    | Children | Y axis                  |
| $conn_label | Children | OPTIONAL string label   |
| $conn_ldir  | Children | [direction,rotation]    |
| $conn_loct  | Children | label octant            |
| $conn_pos   | Children | position                |
| $conn_size  | Children | OPTIONAL connector size |
| $conn_type  | Children | connector type          |


__Parameters:__

__ordinal__  
OPTIONAL connection number


---

### module fl_conn_add

__Syntax:__

    fl_conn_add(connector,size,label)

Adds proper connection symbol (plug or socket) to the scene

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name       | Context   | Description             |
| ---------- | --------- | ----------------------- |
| $conn_ox   | Parameter | connector X axis        |
| $conn_oy   | Parameter | connector Y axis        |
| $conn_pos  | Parameter | connector position      |
| $conn_type | Parameter | connector type (symbol) |


---

### module fl_conn_debug

__Syntax:__

    fl_conn_debug(conns)

Layouts connector symbols.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name        | Context   | Description                  |
| ----------- | --------- | ---------------------------- |
|             | Parameter | see [fl_lay_connectors{}](#module-fl_lay_connectors)      |
| $conn_label | Parameter | connector label              |
| $conn_ldir  | Parameter | label direction              |
| $conn_loct  | Parameter | label octant                 |
| $conn_size  | Parameter | connector size (symbol size) |
| $conn_type  | Parameter | connector type (symbol)      |


__Parameters:__

__conns__  
list of connectors


---

### module fl_connect

__Syntax:__

    fl_connect(son,parent,octant,direction)

See function [fl_connect()](#function-fl_connect) for docs.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name         | Context  | Description                                                    |
| ------------ | -------- | -------------------------------------------------------------- |
| $conn_child  | Children | OPTIONAL child object (undef when direct connector is passed)  |
| $conn_parent | Children | OPTIONAL parent object (undef when direct connector is passed) |


__Parameters:__

__son__  
child to be moved, can be either a connector or a list [object,connector number]

__parent__  
fixed parent, can be either a connector or a list [object,connector number]

__octant__  
parent octant

__direction__  
parent direction


---

### module fl_lay_connectors

__Syntax:__

    fl_lay_connectors(conns)

Layouts children along a list of connectors.

Runtime contexts (see [Runtime contexts](../../foundation/runtime-contexts.md)):

| Name      | Context   | Description         |
| --------- | --------- | ------------------- |
| $conn_ox  | Parameter | connector X axis    |
| $conn_oy  | Parameter | connector Y axis    |
| $conn_pos | Parameter | connector position  |
|           | Children  | see [fl_conn_Context{}](#module-fl_conn_context) |


__Parameters:__

__conns__  
list of connectors


