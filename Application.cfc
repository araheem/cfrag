<cfcomponent output="false">
  <cfset this.name = "RAGChatbot">
  <cfset this.applicationTimeout = createTimeSpan(0,2,0,0)>
  <cfset this.sessionManagement = true>
  <cfset this.sessionTimeout = createTimeSpan(0,0,30,0)>
  <cfset this.datasource = "ragdb">
  <cfset this.javaSettings = {
    loadPaths = ["./libs"],
    //loadColdFusionClassPath = true,
     reloadOnChange: true,
     ignoreBundles: true
  }>
  <cffunction name="onApplicationStart" returnType="boolean" output="false">
    <cfset application.apiKey = "Enter your OpenAI API key here" />
    <!--- Centralized paths/settings --->
    <cfset application.paths = {
      uploads: expandPath("./uploads/"),
      libs: expandPath("./libs/"),
      tikaJar: expandPath("./libs/tika-app-3.1.0.jar")
    }>
    <cfset application.settings = {
      allowReset: true
    }>
    <cfreturn true>
  </cffunction>

  <cffunction name="onRequestStart" returnType="void" output="false">
    <cfset request.startTime = now() />
    <cfset request.requestId = createUUID() />
    <cfset request.userAgent = CGI.HTTP_USER_AGENT />
    <cfset request.ipAddress = CGI.REMOTE_ADDR />
    <cfset onApplicationStart() />
    <!--- Build dynamic baseUrl for internal links/cfhttp --->
    <cfset request.isHttps = (structKeyExists(CGI, "HTTPS") and lcase(CGI.HTTPS) eq "on") or (structKeyExists(CGI, "SERVER_PORT_SECURE") and CGI.SERVER_PORT_SECURE eq 1) />
    <cfset request.scheme = request.isHttps ? "https" : "http" />
    <cfset request.baseUrl = request.scheme & "://" & CGI.HTTP_HOST />
    <!--- Optional: reset app via URL parameter ?resetapp=yes --->
    <cfif structKeyExists(url, "resetapp") and application.settings.allowReset and lcase(url.resetapp) eq "yes">
      <cftry>
        <cftransaction>
          <cfquery>DELETE FROM rag_chunks</cfquery>
          <cfquery>DELETE FROM uploaded_files</cfquery>
        </cftransaction>
        <cfset uploadDir = application.paths.uploads />
        <cfdirectory action="list" directory="#uploadDir#" name="qFiles" />
        <cfloop query="qFiles">
          <cfif qFiles.type EQ "file">
            <cffile action="delete" file="#qFiles.directory#/#qFiles.name#" />
          </cfif>
        </cfloop>
        <cfcatch></cfcatch>
      </cftry>
      <cfset applicationStop() />
      <cfheader statuscode="302" statustext="Found" />
      <cfheader name="Location" value="/index.cfm" />
      <cfabort>
    </cfif>
   </cffunction> 
</cfcomponent>
