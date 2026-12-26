sheffield.svg: sheffield-fixed.osm maporizer.xsl style.css
	java -jar saxon.jar -s:$< -xsl:maporizer.xsl -o:$@ param=value
	@echo Done

sheffield-fixed.osm: sheffield.osm fix-osm.xsl
	java -jar saxon.jar -s:$< -xsl:fix-osm.xsl -o:$@

sheffield.osm: sheffield.osm.pbf
	./osmconvert64 $< > $@



%.osm: %.osm.pbf
	./osmconvert64 $< > $@

%-fixed.osm: %.osm fix-osm.xsl
	java -jar saxon.jar -s:$< -xsl:fix-osm.xsl -o:$@

%.svg: %-fixed.osm maporizer.xsl style.css
	java -jar saxon.jar -s:$< -xsl:maporizer.xsl -o:$@
