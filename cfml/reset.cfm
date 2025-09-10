<cfparam name="form.confirm" default="no" />
<cfif NOT application.settings.allowReset>
  <cfoutput>Reset is disabled.</cfoutput>
  <cfabort>
</cfif>

<html>
<head>
  <title>Reset App</title>
  <link href="https://cdn.jsdelivr.net/npm/tailwindcss@2.2.19/dist/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50">
  <cfinclude template="/cfml/_nav.cfm" />
  <div class="container mx-auto max-w-2xl p-6">
    <h1 class="text-2xl font-bold mb-4">Reset Application</h1>

    <cfif form.confirm EQ "yes">
      <cftransaction>
        <cfquery>DELETE FROM rag_chunks</cfquery>
        <cfquery>DELETE FROM uploaded_files</cfquery>
      </cftransaction>
      <!--- Delete files from uploads directory --->
      <cfset uploadDir = application.paths.uploads />
      <cfdirectory action="list" directory="#uploadDir#" name="qFiles" />
      <cfloop query="qFiles">
        <cfif qFiles.type EQ "file">
          <cffile action="delete" file="#qFiles.directory#/#qFiles.name#" />
        </cfif>
      </cfloop>
      <div class="p-4 bg-green-100 text-green-800 rounded">Application data has been reset.</div>
    <cfelse>
      <form method="post" class="space-y-4">
        <p class="text-sm text-gray-700">This will delete all chunks, uploads, and database records. This action cannot be undone.</p>
        <input type="hidden" name="confirm" value="yes" />
        <button class="bg-red-600 text-white px-4 py-2 rounded hover:bg-red-700" type="submit">Confirm Reset</button>
      </form>
    </cfif>
  </div>
</body>
</html>

