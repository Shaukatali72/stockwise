import tempfile
import unittest
from pathlib import Path
from fastapi.testclient import TestClient
from backend.app import create_app

class ApiTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.path = Path(self.temp.name) / 'test.sqlite'
        self.token = 't' * 32
        self.client = TestClient(create_app(self.path, self.token))
        self.headers = {'Authorization': 'Bearer ' + self.token}

    def tearDown(self):
        self.client.close()
        self.temp.cleanup()

    def test_health_and_auth(self):
        self.assertEqual(self.client.get('/health').json(), {'status': 'ok'})
        self.assertEqual(self.client.get('/v1/records').status_code, 401)
        self.assertEqual(self.client.get('/v1/records', headers=self.headers).status_code, 200)

    def test_update_persists_and_rejects_stale_revision(self):
        record = self.client.get('/v1/records', headers=self.headers).json()[0]
        route = '/v1/records/' + record['id'] + '/action'
        body = {'value': '-5', 'revision': record['revision']}
        response = self.client.post(route, json=body, headers=self.headers)
        self.assertEqual(response.status_code, 200, response.text)
        updated = response.json()
        self.assertEqual(updated['revision'], 1)
        self.assertNotEqual((record['status'], record['value']), (updated['status'], updated['value']))
        self.assertEqual(self.client.post(route, json=body, headers=self.headers).status_code, 409)
        with TestClient(create_app(self.path, self.token)) as client:
            self.assertEqual(client.get('/v1/records', headers=self.headers).json()[0], updated)

    def test_not_found(self):
        self.assertEqual(self.client.post('/v1/records/missing/action', json={'value':'1','revision':0}, headers=self.headers).status_code, 404)

    def test_invalid_input_does_not_mutate(self):
        record = self.client.get('/v1/records', headers=self.headers).json()[0]
        response = self.client.post('/v1/records/' + record['id'] + '/action', json={'value':'-99999','revision':0}, headers=self.headers)
        self.assertEqual(response.status_code, 422)
        self.assertEqual(self.client.get('/v1/records', headers=self.headers).json()[0], record)
