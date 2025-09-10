<cfquery name="q">
  SELECT file_name, status, created_at FROM uploaded_files
  ORDER BY created_at DESC
</cfquery>

<html>
<head>
  <title>Upload Dashboard</title>
  <link href="https://cdn.jsdelivr.net/npm/tailwindcss@2.2.19/dist/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-gray-50">
  <cfinclude template="/cfml/_nav.cfm" />
  <div class="p-6 container mx-auto max-w-5xl">
  <h1 class="text-2xl font-bold mb-4">Uploaded Files Dashboard</h1>

  <form action="export_chunks.cfm" method="post" class="flex flex-wrap items-end gap-4 mb-4">
    <div>
      <label class="block text-sm font-medium">Start Date</label>
      <input type="date" name="startDate" class="border px-2 py-1 rounded" />
    </div>
    <div>
      <label class="block text-sm font-medium">End Date</label>
      <input type="date" name="endDate" class="border px-2 py-1 rounded" />
    </div>
    <div>
      <label class="block text-sm font-medium">Source Type</label>
      <select name="sourceType" class="border px-2 py-1 rounded">
        <option value="">All</option>
        <option value="pdf">PDF</option>
        <option value="doc">DOC</option>
        <option value="web">Web</option>
        <option value="sql">SQL</option>
      </select>
    </div>
    <div>
      <button type="submit" class="bg-indigo-600 text-white px-4 py-2 rounded hover:bg-indigo-700 mt-6">
       Export Filtered
      </button>
    </div>
  </form>

  <form action="scrape_import.cfm" method="post" class="mt-8">
    <label class="block text-sm font-medium mb-1">Scrape from URLs or Sitemap:</label>
    <textarea name="inputURLs" rows="4" class="w-full border rounded p-2" placeholder="https://example.com/"></textarea>
    <button type="submit" class="mt-2 bg-blue-600 text-white px-4 py-2 rounded hover:bg-blue-700">Scrape & Import</button>
  </form>
  <cfoutput>
  <table class="w-full table-auto bg-white shadow rounded mt-8">
    <thead class="bg-gray-200 text-left">
      <tr>
        <th class="p-2">File Name</th>
        <th class="p-2">Status</th>
        <th class="p-2">Uploaded At</th>
      </tr>
    </thead>
    <tbody>
      <cfloop query="q">
        <tr class="border-t">
          <td class="p-2">#q.file_name#</td>
          <td class="p-2">
            <cfif q.status EQ 'Done'>
              <span class="text-green-600 font-semibold">Done</span>
            <cfelseif q.status EQ 'Processing'>
              <span class="text-yellow-600 font-semibold">Processing</span>
            <cfelse>
              <span class="text-red-600 font-semibold">Error</span>
            </cfif>
          </td>
          <td class="p-2">#dateFormat(q.created_at, 'yyyy-mm-dd')# #timeFormat(q.created_at, 'HH:mm:ss')#</td>
        </tr>
      </cfloop>
    </tbody>
  </table>
  </cfoutput>
  </div>
</body>
</html>
