<x:transform xmlns:x="http://www.w3.org/1999/XSL/Transform" version="1.0"
           xmlns="http://www.w3.org/2000/svg"
           xmlns:xlink="http://www.w3.org/1999/xlink">

  <x:param name="W" select="5000"/>
  <x:param name="H" select="5000"/>
  <x:param name="pxWidth" select="'1000px'"/>
  <x:param name="pxHeight" select="'1000px'"/>
  <x:param name="border" select="200"/>
  <x:param name="bottom-border" select="800"/>
  <x:param name="title" select="'SHEFFIELD'"/>
  <x:param name="subtitle" select="'South Yorkshire'"/>

  <x:param name="bgCol" select="'white'"/>

  <x:variable name="border-width" select="$W - (2 * $border)"/>
  <x:variable name="border-height" select="$H - $border - $bottom-border"/>
  <x:variable name="F" select="($border-width div $border-height) * 1.6"/>

  <x:variable name="minLon" select="/osm/bounds/@minlon"/>
  <x:variable name="maxLon" select="/osm/bounds/@maxlon"/>
  <x:variable name="minLat" select="/osm/bounds/@minlat"/>
  <x:variable name="maxLat" select="/osm/bounds/@maxlat"/>

  <x:output indent="yes"/>

  <x:template match="/">
    <x:message>minLon: <x:value-of select="$minLon"/></x:message>
    <x:message>maxLon: <x:value-of select="$maxLon"/></x:message>
    <x:message>minLat: <x:value-of select="$minLat"/></x:message>
    <x:message>maxLat: <x:value-of select="$maxLat"/></x:message>
    <x:apply-templates/>
  </x:template>

  <x:template match="osm">
    <svg version="1.1" viewBox="0 0 {$W} {$H}" width="{$pxWidth}" height="{$pxHeight}" id="svgroot">
      <style><x:value-of select="unparsed-text('style.css')"/></style>

      <rect x="0" y="0" width="{$W}" height="{$H}" class="background"/>

      <g transform="matrix({($W - 2 * $border) div $F}, 0, 0, {$H - $border - $bottom-border}, {$border}, {$border})">

        <x:variable name="deltaLon" select="$maxLon - $minLon"/>
        <x:variable name="deltaLat" select="$maxLat - $minLat"/>
        <x:variable name="Ao" select="$deltaLon div $deltaLat"/>

        <x:variable name="trans2">
          <x:choose>
            <x:when test="$Ao > $F">
              <x:variable name="alphaX" select="$minLon + ($deltaLon - $deltaLat * $F) div 2"/>
              <x:variable name="alphaY" select="$maxLat"/>
              <x:variable name="betaX" select="$maxLon - ($deltaLon - $deltaLat * $F) div 2"/>
              <x:variable name="betaY" select="$minLat"/>

              <x:variable name="sx" select="$F div ($betaX - $alphaX)"/>
              <x:variable name="sy" select="1 div ($betaY - $alphaY)"/>
              <x:variable name="tx" select="- $sx * $alphaX"/>
              <x:variable name="ty" select="- $sy * $alphaY"/>

              <x:value-of select="concat('matrix(',$sx,',0,0,',$sy,',',$tx,',',$ty,')')"/>

            </x:when>
            <x:otherwise>
              <x:variable name="alphaX" select="$minLon"/>
              <x:variable name="alphaY" select="$maxLat - ($deltaLat - $deltaLon div $F) div 2"/>
              <x:variable name="betaX" select="$maxLon"/>
              <x:variable name="betaY" select="$minLat + ($deltaLat - $deltaLon div $F) div 2"/>

              <x:variable name="sx" select="$F div ($betaX - $alphaX)"/>
              <x:variable name="sy" select="1 div ($betaY - $alphaY)"/>
              <x:variable name="tx" select="- $sx * $alphaX"/>
              <x:variable name="ty" select="- $sy * $alphaY"/>

              <x:value-of select="concat('matrix(',$sx,',0,0,',$sy,',',$tx,',',$ty,')')"/>

            </x:otherwise>
          </x:choose>
        </x:variable>

        <g transform="{$trans2}" id="trans2">
          <!--
          <x:apply-templates
              select="(way|relation)[tag[@k='leisure' and
                      (@v='common' or
                      @v='park' or
                      @v='golf_course' or
                      @v='pitch' or
                      @v='nature_reserve' or
                      @v='garden' or
                      @v='playground')]]"
              mode="park"/>

          <x:apply-templates
              select="(way|relation)[(tag[@k='landuse' and
                      (@v='cemetery' or
                      @v='meadow' or
                      @v='village_green' or
                      @v='allotments')] or (tag[@k='natural']))]"
              mode="park"/>

          <x:apply-templates
              select="(way|relation)[tag[@k='landuse' and @v='farmland']]" mode="farmland"/>

          <x:apply-templates
              select="(way|relation)[tag[@k='landuse' and @v='industrial']]" mode="industrial"/>
          -->
          <!--
          <x:apply-templates
              select="(way|relation)[tag[@k='natural' and @v='wood']]"
              mode="park"/>
          -->
          <g id="waterway" class="waterway">
            <x:apply-templates
                select="(way|relation)[tag[@k='waterway' and (@v='canal' or @v='river')]]"
                mode="waterway"/>
          </g>

          <g id="ways-xl" class="way xl">
            <x:apply-templates
                select="way[tag[@k='highway' and (@v='primary' or
                        @v='primary_link' or
                        @v='trunk' or
                        @v='trunk_link')]]"
                mode="road"/>
          </g>

          <g id="ways-l" class="way l">

            <x:apply-templates
                select="way[tag[@k='highway' and @v='secondary']]"
                mode="road"/>
          </g>

          <g id="ways-m" class="way m">
            <x:apply-templates
                select="way[tag[@k='highway' and (@v='tertiary' or
                        @v='unclassified')]]"
                mode="road"/>
          </g>

          <g id="ways-s" class="way s">
            <x:apply-templates
                select="way[tag[@k='highway' and @v='residential']]"
                mode="road"/>
          </g>

          <g id="ways-xs" class="way xs">
            <x:apply-templates
                select="way[tag[@k='highway' and @v='pedestrian']]"
                mode="road"/>
          </g>

          <g id="ways-rw" class="way xs">
            <x:apply-templates
                select="way[tag[@k='railway' and @v='rail']]"
                mode="road"/>
          </g>
        </g>
      </g>


      <!-- clipping rectangles -->
      <rect x="{$border div 2}" y="{$border div 2}"
            width="{$W - $border}" height="{$H - $bottom-border}"
            fill="none" stroke="{$bgCol}" stroke-width="{$border}"/>

      <rect x="0" y="{$H - $bottom-border}"
            width="{$W}" height="{$bottom-border}"
            fill="{$bgCol}" />

      <x:variable name="Z" select="20000"/>
      <rect x="{-$Z div 2}" y="{-$Z div 2}"
            width="{$W + $Z}" height="{$H + $Z}"
            fill="none" stroke="white" stroke-width="{$Z}"/>

      <!-- thin border around map -->
      <rect x="{$border}" y="{$border}"
            width="{$border-width}"
            height="{$border-height}"
            class="border"/>

      <!-- thick border around map -->
      <rect x="{$border - 50}" y="{$border - 50}"
            width="{$border-width + 100}"
            height="{$border-height + 100}"
            class="border-thick"/>

      <text
          x="{$W div 2}" y="{$H - 280}"
          font-size="500"
          text-anchor="middle"
          class="title"><x:value-of select="$title"/></text>

      <text
          x="{$W div 2}" y="{$H}"
          font-size="200"
          text-anchor="middle"
          class="title"><x:value-of select="$subtitle"/></text>
   </svg>
  </x:template>

  <x:template match="way" mode="road">
    <x:call-template name="path"/>
  </x:template>

  <x:template match="way" mode="water">
    <x:call-template name="path">
      <x:with-param name="class" select="'water'"/>
    </x:call-template>
  </x:template>

  <x:template match="way" mode="waterway">
    <x:call-template name="path">
      <x:with-param name="class" select="'waterway'"/>
    </x:call-template>
  </x:template>

  <x:template name="path">
    <x:param name="way" select="."/>
    <x:param name="class" select="''"/>
    <path class="{$class}" id="{$way/@id}">
      <x:attribute name="d">
        <x:for-each select="$way/nd">
          <x:variable name="node" select="id(@ref)"/>
          <x:value-of select="if (position() = 1) then 'M' else ' L'"/>
          <x:value-of select="concat($node/@lon,',',$node/@lat)"/>
        </x:for-each>
      </x:attribute>
    </path>
  </x:template>

</x:transform>
