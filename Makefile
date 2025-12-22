api:
	uvicorn api.app:app --reload --port 8001

dq:
	curl -X POST "http://127.0.0.1:8001/dq/run" \
		-H "Content-Type: application/json" \
		-d '{"table_name":"MART_EXEC_KPI_DAILY","suite_name":"exec_kpi_suite_v2"}'

