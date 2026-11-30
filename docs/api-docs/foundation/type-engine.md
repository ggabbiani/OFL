# package foundation/type-engine {#package-foundationtype-engine}

## Dependencies {#Dependencies}

```mermaid
graph LR
    A1[foundation/type-engine] --o|include| A2[foundation/core]
    A1 --o|use| A3[foundation/bbox-engine]
```

## Functions {#Functions}

---

### function fl_Object {#function-fl_Object}

__Syntax:__

```text
fl_Object(bbox,pload,name,description,engine,nominal,supported_verbs,others=[])
```

Base constructor for OFL pseudo-objects.


__Parameters:__

__bbox__  
mandatory bounding-box

__pload__  
optional payload

__name__  
optional name

__description__  
optional description

__engine__  
optional engine string

__nominal__  
nominal value

__supported_verbs__  
optional list of the verbs supported by the object (see [fl_supportedVerbs()](core.md#function-fl_supportedVerbs))

__others__  
optional other key/value list to be concatenated.


