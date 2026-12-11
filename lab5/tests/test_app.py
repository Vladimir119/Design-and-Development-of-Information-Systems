import importlib.util
import json
import threading
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import urlopen

import pytest

spec = importlib.util.spec_from_file_location('app', Path(__file__).parents[1] / 'app/app.py')
app = importlib.util.module_from_spec(spec)
spec.loader.exec_module(app)


@pytest.fixture
def server():
    httpd = app.ThreadingHTTPServer(('127.0.0.1', 0), app.Handler)
    thread = threading.Thread(target=httpd.serve_forever)
    thread.start()
    yield f'http://127.0.0.1:{httpd.server_port}'
    httpd.shutdown()
    thread.join()
    httpd.server_close()


def test_health(server):
    with urlopen(server + '/health') as response:
        assert response.status == 200
        assert json.load(response) == {'status': 'ok'}


def test_message(server, monkeypatch):
    monkeypatch.setenv('APP_MESSAGE', 'Test message')
    with urlopen(server + '/') as response:
        assert json.load(response)['message'] == 'Test message'


def test_missing(server):
    with pytest.raises(HTTPError) as error:
        urlopen(server + '/missing')
    assert error.value.code == 404
