**Fill `{name}` places**

```
Template t = Template::make();  t.set("name", "Lan");
String out = t.fill(form);                        // form comes from a file; a name without a value stays
String miss = t.missing(form);                    // the first name that has no value
```
In a text written inside the program, `{x}` is filled by the compiler: write `{{x}}` to keep the braces.
