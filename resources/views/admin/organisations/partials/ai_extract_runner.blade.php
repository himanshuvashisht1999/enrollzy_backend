{{--
    Runs an AI extraction without hitting Cloudflare's 100-second limit (error 524): the server answers at once with a job id
    and works in the background; this asks every 5 seconds until the result is there. Resolves with the same reply the old
    single request gave ({success, data, mode, ...}); rejects with a readable message. Used by AI Create and Missing Info.
--}}
<script>
    window.aiExtractRun = async function (body, onWait) {
        const headers = {'Content-Type': 'application/json', 'Accept': 'application/json', 'X-CSRF-TOKEN': "{{ csrf_token() }}", 'X-Requested-With': 'XMLHttpRequest'};
        const readJson = async (response) => {
            const type = response.headers.get('content-type') || '';
            if (!type.includes('application/json')) {
                if ([502, 503, 504, 520, 522, 524].includes(response.status)) return {transient: true, status: response.status};
                throw new Error('Server returned HTTP ' + response.status + ' (non-JSON response). Please check server logs.');
            }
            return Object.assign({httpStatus: response.status}, await response.json());
        };

        const start = await readJson(await fetch("{{ route('admin.ai-organisations.extract') }}", {method: 'POST', headers, body: JSON.stringify(Object.assign({}, body, {async: 1}))}));
        if (start.transient) throw new Error('The server did not answer (' + start.status + '). Please try again.');
        if (!start.queued) {
            if (!start.success) throw new Error(start.message || ('Server error (' + start.httpStatus + ')'));
            return start;
        }

        const statusUrl = "{{ route('admin.ai-organisations.extract-status', ['job' => '__JOB__']) }}".replace('__JOB__', start.job);
        const began = Date.now();
        let misses = 0;
        while (true) {
            await new Promise(r => setTimeout(r, 5000));
            const seconds = Math.round((Date.now() - began) / 1000);
            if (typeof onWait === 'function') onWait(seconds);
            if (seconds > 25 * 60) throw new Error('The AI is still working after 25 minutes. Please try again later with fewer items or search off.');
            let state;
            try {
                state = await readJson(await fetch(statusUrl, {headers: {'Accept': 'application/json'}}));
            } catch (e) {
                if (++misses > 6) throw e;           // a few network hiccups are fine while waiting
                continue;
            }
            if (state.transient) continue;
            if (state.status === 'running') continue;
            if (!state.success) throw new Error(state.message || 'The extraction failed.');
            return state;
        }
    };
</script>
