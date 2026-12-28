# Showcase

A demonstration for various concepts of markdown.

## Unicode

Some non-ascii words: češnja, žaba, el niño...

## Text Formatting

Basic formatting includes **bold**, *italic*, and ***bold italic*** text. You can also use ~~strikethrough~~ and `inline code`.

## Attributes

It is possible to attach (all optional) attributes to the text:

- explicit identifier for chapters and subchapters `{#my-id}`
- zero or more classes `{.cls}`
- zero or more key-value pairs `{key=val}`

... to a span or chapter. For example:

```markdown
# Chapter {#my-id .class1 .class2 key1=val1 key2=val2}
```

Each chapter automatically gets an identifier, based on the title (for example
`chapter` or `chapter-1` if there are more titles with the same name). If set
explicitely, it must be unique throughout the document. For consistency, use
the following rules:

- `_c-chapter-name` to tag chapters
- `_f-figure-name` for figures
- `_t-table-name` for tables

The following class definitions and key-value pairs are used for custom
filters:

- `{.info}, {.warning}` (or `::: info`) for boxes
- `{review="Some Name"}` for reviewer definition
- `[]{.review-by-chapter}` for reviewers table placement
- `[]{.review-by-author}` for reviewers table placement
- `{index="some-value"}` what to put into the alphabetical index table
- `[]{.index-table}` for alphabetical index table placement

Try this...

```bash
echo '# chapter {#id1 .class1 .class2 tag1="val1" tag2="val2"}' \
| pandoc -t native
```

## Headings { review="Mojca Novak" }

### Level 3 Heading
#### Level 4 Heading { review="Janez Novak" }
##### Level 5 Heading
###### Level 6 Heading

## Lists

### Unordered Lists

* Level 1, item 1
* Level 1, item 2

  * Level 2, item 1

    * Level 3, item 1
    * Level 3, item 2
  * Level 2, item 2
* Level 1, item 3

### Ordered Lists

1. First item
2. Second item

   1. Sub-item (a)
   2. Sub-item (b)

      1. Sub-sub-item (i)
      2. Sub-sub-item (ii)
3. Third item

### Definition Lists

Term 1
: Definition of term 1, which can be quite long and wrap onto multiple lines.
Still part of the same definition.

Term 2
: Definition of term 2.

## Tables

Example

| Feature | Description | Support |
|---------|------------|---------|
| Tables | Basic tables with alignment | ✓ |
| Lists | Ordered and unordered lists | ✓ |
| Code | Syntax highlighting | ✓ |

Table: Example of table syntax in Markdown.

Example

| Syntax   | Description         | Test              |
| -------- | ------------------- | ----------------- |
| Header 1 | Header 2            | Header 3          |
| `:--`    | `--:` (right align) | `:-:` (center)    |
| Left     | Right               | Center            |
| **Bold** | *Italic*            | ~~Strikethrough~~ |

Table: Example of table syntax.

## Code Blocks

python:

```python
def hello_world():
    print("Hello, World!")
```

bash:

```bash
cd
echo "Hello world"
sudo ls -l /
```

## Images

Here's an example image:

![Example PNG image](img1.png){ width=5.5cm height=auto }

Here's an example image:

![Example SVG image](img2.svg){ width=5.5cm height=auto }

An image (![star](star.png){width=1.2em}) can also be placed inline.

### Same page test

Test...

::: same-page
We want to keep this on the same page (only relevant on some output
types, like PDF).

- test
- test
- test
- test
- test
- test
- test
- test
- test
:::

## Cross-references

The *link* notation is used for cross references..., for example:

```markdown
See [Tables](#tables) for more information.
```

... will result in: See [Tables](#tables) for more information. See also
[special subchapter](#_c-special-subchapter) with explicit identifier.

### subchapter {#_c-special-subchapter index="subchapter"}

This is a subchapter with explicit identifier and index entry.

## Indices { index="index|abecedno kazalo|alphabetical" }

Put index label anywhere in a document (even in a header), use `|` as a
separator to insert multiple indices to the same point in a document.

```markdown
[]{index="my label"}
[]{index="my label|other"}
```

[]{index="index1"}

Some more indices []{index="češnja in višnja"}.

Some text...

\newpage

Yet more indices []{index="žaba"}.

[Another index1]{index="index1"}, but on a different page.
[]{index="index2"}
Also try capital letters []{index="Češnja with capital"}.

A filter will capture all of them and create an alphabetical index table where
requested. See [Index chapter](#index).

###  Index

[]{.index-table}

## Footnotes

Here's a sentence with a footnote[^1].

[^1]: This is the footnote content.

Another sentence with multiple footnotes.[^a][^b]

[^a]: First footnote text.

[^b]: Second footnote text.

## Bibliography and citations

- Here is a citation to a classic work in adaptation: [@doe2023example].
- Multiple citations: [@doe2023example; @smith2024handbook].
- Citation with page number: [@smith2024handbook p. 42].

## Horizontal Rule

---

## Custom Divs

::: info
Just for your information...

- item1
- item2
:::

::: {.warning}
This is a warning message.
:::

::: {author="Jane Doe"}
The only limit to our realization of tomorrow is our doubts of today.
:::

### Procedures

Follow this procedure:

::: procedure
- say hello
```bash
echo "hello"
```
- relax
- this is it
:::

## Other custom forms

For example the `!login` directive like this

```
!login user1 passwd1234
```

..., can be processd in lua filter, to get this result:

!login user1 passwd1234

More passwords are supported too, just separate by space:

!login user2 pass1 pass2

## Blockquotes

A simple bock

> This is a note...

And nested

> This is a top-level blockquote.
>
> > This is a nested blockquote.
> >
> > * And it can contain lists
> > * Or other blockquotes
> >
> >   > Nested again!
>
> Back to level 1.
> And you can include formatting like **bold** and *italic* inside.

More regular text...

## Links

* Inline link: [Pandoc Homepage](https://pandoc.org)
* Reference-style link: [GitHub][gh]
* Auto-link: [https://www.example.com](https://www.example.com)

[gh]: https://github.com "GitHub"

## Manual pagebreak

Some content..., inserting manual `\newpage`.

\newpage

This other content will start on the new page (with PDF or similar output).

