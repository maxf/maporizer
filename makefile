.PRECIOUS: %-fixed.osm

%-fixed.osm: %.xml fix-osm.xsl
	java -jar saxon.jar -s:$< -xsl:fix-osm.xsl -o:$@

%.svg: %-fixed.osm maporizer.xsl style.css
	java -jar saxon.jar -s:$< -xsl:maporizer.xsl -o:$@
	@echo done
