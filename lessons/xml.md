# Lesson: read and write XML

1. `XmlDoc d = Xml::parse(text);` and check `d.ok`.
2. Walk the children with `first` and `next`.
3. `XmlWriter w = Xml::writer();` `w.start("a"); w.attr("x", "1"); w.text("hi");` and `w.take()`.
