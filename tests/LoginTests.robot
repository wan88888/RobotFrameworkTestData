*** Settings ***
Documentation     登录功能测试套件
...               使用 Google Sheet 作为测试数据源，支持数据驱动测试
Resource          ../resources.robot

Suite Setup       Setup Login Suite
Suite Teardown    Close All Browsers

Test Tags         login    smoke

*** Variables ***
${SHEET_NAME}    LoginData

*** Keywords ***
Setup Login Suite
    [Documentation]    测试套件初始化：加载配置、打开浏览器、获取测试数据
    Load Config From Google Sheet
    Open Browser To Base URL
    ${rows}=    Get Sheet Data    ${SHEET_NAME}
    Set Suite Variable    ${TEST_DATA}    ${rows}

Execute Login Test
    [Documentation]    执行单个登录测试用例
    ...    Arguments:
    ...    - test_case_id: 测试用例ID
    ...    - username: 用户名
    ...    - password: 密码
    ...    - expected_result: 预期结果 (success/failure)
    [Arguments]    ${test_case_id}    ${username}    ${password}    ${expected_result}
    Log To Console    Testing: ${test_case_id} - ${username}
    Do Login    ${username}    ${password}
    Run Keyword If    '${expected_result}'=='success'
    ...    Validate Successful Login
    Run Keyword If    '${expected_result}'=='failure'
    ...    Validate Unsuccessful Login
    Go To    ${BASE_URL}

*** Test Cases ***
Run All Login Tests From Google Sheet
    [Documentation]    从 Google Sheet 读取测试数据并执行所有登录测试
    [Tags]    data-driven
    FOR    ${row}    IN    @{TEST_DATA}
        Run Keyword And Continue On Failure
        ...    Execute Login Test
        ...    ${row['TestCaseID']}
        ...    ${row['Username']}
        ...    ${row['Password']}
        ...    ${row['Expected Result']}
    END
