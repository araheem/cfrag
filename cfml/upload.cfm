<html>
<head>
  <title>Upload</title>
  <link href="https://cdn.jsdelivr.net/npm/tailwindcss@2.2.19/dist/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50">
  <cfinclude template="/cfml/_nav.cfm" />
  <div class="container mx-auto max-w-3xl p-6">
    <h1 class="text-2xl font-bold mb-4">Upload New Catalog</h1>
    <form action="upload.cfm" method="post" enctype="multipart/form-data" class="flex items-center gap-4 mb-6">
      <input type="file" name="catalogFile" accept=".pdf,.doc,.docx" class="border px-4 py-2 rounded w-full" />
      <button type="submit" class="bg-green-600 text-white px-4 py-2 rounded hover:bg-green-700">Upload</button>
    </form>

<cfif structKeyExists(form, "catalogFile")>
  <cfset uploadDir = application.paths.uploads />
  <cffile action="upload"
          fileField="catalogFile"
          destination="#uploadDir#"
          nameConflict="makeunique"
          result="uploadResult" />

  <!--- Store file record in uploaded_files table --->
  <cfset uploadedFile = uploadDir & uploadResult.serverFile />
  <cfquery>
    INSERT INTO uploaded_files (file_name, file_path, status)
    VALUES (
      <cfqueryparam value="#uploadResult.serverFile#" cfsqltype="cf_sql_varchar">,
      <cfqueryparam value="#uploadedFile#" cfsqltype="cf_sql_varchar">,
      'Processing'
    )
  </cfquery>

  <!--- Trigger async processing via cfhttp using dynamic baseUrl --->
  <cfset processUrl = request.baseUrl & "/cfml/process_upload.cfm?filePath=" & URLEncodedFormat(uploadedFile) />
  <cfhttp url="#processUrl#" method="get" />
 
  <cfoutput>
    <div class="p-3 bg-blue-100 text-blue-900 rounded">File uploaded and sent for processing: #uploadResult.serverFile#</div>
  </cfoutput>
<cfelse>
  <cfoutput><div class="p-3 bg-yellow-100 text-yellow-900 rounded">No file selected. Please try again.</div></cfoutput>
</cfif>

<cfif structKeyExists(form, "userPrompt") and len(trim(form.userPrompt))>
  <cfset userPrompt = form.userPrompt>
  <!-- Step 1: Embed user question -->
  <cfset bodyStruct = {
    "model" = "text-embedding-3-small",
    "input" = userPrompt
  } />
  <cfhttp url="https://api.openai.com/v1/embeddings" method="post">
    <cfhttpparam type="header" name="Authorization" value="Bearer  #application.apiKey#" />
    <cfhttpparam type="header" name="Content-Type" value="application/json" />
    <cfhttpparam type="body" value="#serializeJSON(bodyStruct)#" />
  </cfhttp>
  <cfset embedJSON = DeserializeJSON(cfhttp.filecontent) />
  <cfset embedding = embedJSON.data[1].embedding />
  <cfset embStr = "[" & ArrayToList(embedding, ",") & "]" />

  <!-- Step 2: Retrieve related chunks -->
  <cfquery name="relatedChunks">
    SELECT chunk_text,
           embedding <-> <cfqueryparam value="#embStr#" cfsqltype="cf_sql_varchar"> AS distance
    FROM rag_chunks
    ORDER BY distance ASC
    LIMIT 5
  </cfquery>

  <cfset contextText = "" />
  <cfloop query="relatedChunks">
    <cfset contextText &= chunk_text & chr(10) />
  </cfloop>
  <cfset prompt = "Use the following context to answer the question.\n\n" & contextText & "\n\nQuestion: " & userPrompt />

  <!-- Step 3: Ask GPT -->
  <cfset chatBody = {
    "model" = "gpt-4",
    "messages" = [
      {"role" = "system", "content" = "You are a helpful assistant for rag topics."},
      {"role" = "user", "content" = prompt}
    ]
  } />
  <cfhttp url="https://api.openai.com/v1/chat/completions" method="post">
    <cfhttpparam type="header" name="Authorization" value="Bearer  #application.apiKey#" />
    <cfhttpparam type="header" name="Content-Type" value="application/json" />
    <cfhttpparam type="body" value="#serializeJSON(chatBody)#" />
  </cfhttp>
  <cfset gptResponse = DeserializeJSON(cfhttp.fileContent) />
  <cfoutput>#gptResponse.choices[1].message.content#</cfoutput>
  </cfif>
    </div>
</body>
</html>