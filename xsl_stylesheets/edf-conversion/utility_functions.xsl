<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:utils="http://utility/functions"
  exclude-result-prefixes="xs"
  version="2.0">
  
  <xsl:function name="utils:compareCI">
    <xsl:param name="string1"/>
    <xsl:param name="string2"/>
    <xsl:value-of select="compare(upper-case($string1),upper-case($string2))"/>
  </xsl:function>

  <!-- GitHub repository names preserve the case of the commentaryid, while
       Bitbucket slugs (the legacy default gitRepoBase) are always lowercase.
       Only lower-case the repo name for non-GitHub bases, so that
       sctap:hasDocument URLs point at repositories that actually exist
       on case-sensitive systems. See https://github.com/scta/scta-rdf/issues/52 -->
  <xsl:function name="utils:repoName" as="xs:string">
    <xsl:param name="name" as="xs:string"/>
    <xsl:param name="gitRepoBase" as="xs:string"/>
    <xsl:value-of select="if (contains($gitRepoBase, 'github.com')) then $name else lower-case($name)"/>
  </xsl:function>

</xsl:stylesheet>