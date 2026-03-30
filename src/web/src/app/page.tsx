export default function Home() {
  return (
    <main className="flex min-h-screen flex-col items-center justify-center px-4 text-center">
      <h1 className="mb-4 text-4xl font-bold">spec2cloud shell — TypeScript</h1>
      <p className="mb-8 max-w-md text-lg text-gray-600">
        This shell is ready for spec2cloud. Start a Copilot conversation to
        begin building.
      </p>
      <a
        href="/api/health"
        className="text-blue-600 underline hover:text-blue-800"
      >
        API Health Check
      </a>
    </main>
  );
}
