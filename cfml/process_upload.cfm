<cfparam name="url.filePath" />

<cfif NOT fileExists(url.filePath)>
  <cfoutput>Invalid file path.</cfoutput>
  <cfabort>
</cfif>

<cfset tikaPath = application.paths.tikaJar />
<cfset filePath = url.filePath />
<cfset cmd = "java -jar #tikaPath# -t ""#filePath#""" />
<cfexecute name="java" arguments="-jar #tikaPath# -t ""#filePath#""" variable="pdfText" timeout="10"></cfexecute>


<!--- Chunk the text into 500-word segments --->
<cfset wordArray = listToArray(htmlEditFormat(pdfText), " ") />
<cfset chunkSize = 500 />
<cfset chunks = [] />
<cfloop from="1" to="#arrayLen(wordArray)#" step="#chunkSize#" index="i">
  <cfset thisChunkSize = min(chunkSize, arrayLen(wordArray) - i + 1) />
  <cfset chunk = arraySlice(wordArray, i, thisChunkSize) />
  <cfset arrayAppend(chunks, arrayToList(chunk, " ")) />
</cfloop>

<cftry>
  <cfloop array="#chunks#" index="chunkText">
    <cfset bodyStruct = {
      "model" = "text-embedding-3-small",
      "input" = chunkText
    } />
    <cfhttp url="https://api.openai.com/v1/embeddings" method="post">
      <cfhttpparam type="header" name="Authorization" value="Bearer  #application.apiKey#" />
      <cfhttpparam type="header" name="Content-Type" value="application/json" />
      <cfhttpparam type="body" value="#serializeJSON(bodyStruct)#" />
    </cfhttp>

    <cfset embedResult = DeserializeJSON(cfhttp.filecontent) />
    <cfif NOT structKeyExists(embedResult, "data")>
      <cfdump var="#embedResult#" label="OpenAI API Error" abort="true" />
      <cfset embedding = "" />
      <cfcontinue>
    </cfif>
    <cfset embedding = "[" & ArrayToList(embedResult.data[1].embedding, ",") & "]" />

    <!--- Insert chunk and embedding into DB --->
    <cfquery>
      INSERT INTO rag_chunks (chunk_text, embedding, source_type, source_name)
      VALUES (
        <cfqueryparam value="#chunkText#" cfsqltype="cf_sql_varchar">,
        <cfqueryparam value="#embedding#" cfsqltype="cf_sql_varchar">::vector,
        'pdf',
        <cfqueryparam value="#getFileFromPath(url.filePath)#" cfsqltype="cf_sql_varchar">
      )
    </cfquery>
  </cfloop>
  <cfoutput>File processed and indexed.</cfoutput>
  <cfcatch>
    <cfquery>
      UPDATE uploaded_files SET status = 'Error' WHERE file_path = <cfqueryparam value="#url.filePath#" cfsqltype="cf_sql_varchar">
    </cfquery>
    <cfoutput>Error: #cfcatch.message#</cfoutput>
  </cfcatch>
</cftry>

