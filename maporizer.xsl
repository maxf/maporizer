<x:transform xmlns:x="http://www.w3.org/1999/XSL/Transform" version="1.0"
           xmlns="http://www.w3.org/2000/svg"
           xmlns:xlink="http://www.w3.org/1999/xlink">

  <x:param name="W" select="5000"/>
  <x:param name="H" select="5000"/>
  <x:param name="pxWidth" select="'1000px'"/>
  <x:param name="pxHeight" select="'1000px'"/>
  <x:param name="border" select="200"/>
  <x:param name="bottom-border" select="800"/>
  <x:param name="title" select="'S H E F F I E L D'"/>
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
    <svg version="1.1" viewBox="-20 20 {$W+40} {$H+40}" width="{$pxWidth}" height="{$pxHeight}" id="svgroot">
      <style><x:value-of select="unparsed-text('style.css')"/></style>

      <rect id="background" x="0" y="0" width="{$W}" height="{$H}" fill="white" />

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

          <!-- WATER -->
          <g id="waterway-20" stroke-width="0.0002">
            <x:apply-templates
                select="(way|relation)[tag[@k='waterway' and (@v='canal' or @v='river')]]"
                mode="waterway"/>
          </g>


          <!-- ROADS -->
          <g id="ways-xl-12" stroke-width="0.00012">
            <x:apply-templates
                select="way[tag[@k='highway' and (@v='primary' or
                        @v='primary_link' or
                        @v='trunk' or
                        @v='trunk_link')]]"
                mode="road"/>
          </g>

          <g id="ways-l-10" stroke-width="0.00010">
            <x:apply-templates
                select="way[tag[@k='highway' and @v='secondary']]"
                mode="road"/>
          </g>

          <g id="ways-m-8" stroke-width="0.00008">
            <x:apply-templates
                select="way[tag[@k='highway' and (@v='tertiary' or
                        @v='unclassified')]]"
                mode="road"/>
          </g>

          <g id="ways-s-6" stroke-width="0.00006">
            <x:apply-templates
                select="way[tag[@k='highway' and @v='residential']]"
                mode="road"/>
          </g>

          <g id="ways-xs-4" stroke-width="0.00004">
            <x:apply-templates
                select="way[tag[@k='highway' and @v='pedestrian']]"
                mode="road"/>
          </g>

          <g id="ways-rail-4" stroke-width="0.00004">
            <x:apply-templates
                select="way[tag[@k='railway' and @v='rail']]"
                mode="road"/>
          </g>
        </g>
      </g>


      <!-- clipping rectangles -->
      <rect id="clip1"
            x="{$border div 2}" y="{$border div 2}"
            width="{$W - $border}" height="{$H - $bottom-border}"
            fill="none" stroke="{$bgCol}" stroke-width="{$border}"/>

      <rect id="clip2"
            x="0" y="{$H - $bottom-border}"
            width="{$W}" height="{$bottom-border}"
            fill="{$bgCol}" />

      <x:variable name="Z" select="20000"/>
      <rect id="clip3"
            x="{-$Z div 2}" y="{-$Z div 2}"
            width="{$W + $Z}" height="{$H + $Z}"
            fill="none" stroke="white" stroke-width="{$Z}"/>

      <!-- thin border around map -->
      <rect id="thin-border"
            x="{$border}" y="{$border}"
            width="{$border-width}"
            height="{$border-height}"
            fill="none"
            stroke="black"
            stroke-width="10"/>

      <!-- thick border around map -->
      <rect id="thick-border"
            x="{$border - 50}" y="{$border - 50}"
            width="{$border-width + 100}"
            height="{$border-height + 100}"
            fill="none"
            stroke="black"
            stroke-width="20"/>

      <g id="titles">
        <text
            x="{$W div 2}" y="{$H - 330}"
            font-size="400"
            text-anchor="middle"
            class="title"><x:value-of select="$title"/></text>

        <line
            x1="200" y1="{$H - 150}"
            x2="{$H - 200}" y2="{$H - 150}"
            stroke="black"
            stroke-width="5"/>

        <rect x="{$W div 2 - 800}" y="{$H - 270}" width="1600" height="170" fill="white" stroke="none"/>


        <text
            x="{$W div 2}" y="{$H - 100}"
            font-size="170"
            text-anchor="middle"
            class="title"><x:value-of select="$subtitle"/></text>
      </g>

      <rect id="background2" x="0" y="0" width="{$W}" height="{$H}" fill="none" stroke="red" stroke-width="2"/>



   </svg>
  </x:template>

  <x:template match="way" mode="road">
    <x:call-template name="path">
      <x:with-param name="stroke" select="'black'"/>
      <x:with-param name="fill" select="'none'"/>
      <x:with-param name="stroke-linejoin" select="'round'"/>
      <x:with-param name="stroke-linecap" select="'round'"/>
    </x:call-template>
  </x:template>

  <x:template match="way" mode="waterway">
    <x:call-template name="path">
      <x:with-param name="stroke-width" select="0.0002" />
      <x:with-param name="stroke" select="'black'"/>
      <x:with-param name="fill" select="'none'"/>
    </x:call-template>
  </x:template>

  <x:template name="path">
    <x:param name="way" select="."/>
    <x:param name="class" select="''"/>
    <x:param name="stroke" select="'black'"/>
    <x:param name="fill" select="'none'"/>
    <path
        stroke="{$stroke}"
        fill="{$fill}"
        id="{$way/@id}">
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
