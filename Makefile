.PHONY: all clean

all: demo-ds.pdf demo-ds.zh.pdf

demo-ds.pdf: demo-ds.typ tids.typ
	typst compile demo-ds.typ

demo-ds.zh.pdf: demo-ds.zh.typ tids.zh.typ
	typst compile demo-ds.zh.typ

clean:
	rm -f demo-ds.pdf demo-ds.zh.pdf
