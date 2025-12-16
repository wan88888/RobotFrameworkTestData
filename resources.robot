*** Settings ***
Documentation     通用资源文件，包含登录测试所需的关键字和变量
Library           SeleniumLibrary    implicit_wait=10s    screenshot_root_directory=results/screenshots
Library           Collections
Library           GoogleSheetKeywords.py

*** Variables ***
${CONFIG}       NONE
${BASE_URL}     NONE
${BROWSER}      NONE
${TIMEOUT}      NONE


*** Keywords ***
Load Config From Google Sheet
    [Documentation]    从 Google Sheet 的 Config 表加载配置信息
    ${CONFIG}=    Get Config
    Set Suite Variable    ${CONFIG}
    Set Suite Variable    ${BASE_URL}       ${CONFIG['BASE_URL']}
    Set Suite Variable    ${BROWSER}        ${CONFIG['BROWSER']}
    Set Suite Variable    ${TIMEOUT}        ${CONFIG['TIMEOUT']}

Open Browser To Base URL
    [Documentation]    打开浏览器并访问配置的 BASE_URL
    Open Browser    ${BASE_URL}    ${BROWSER}
    Maximize Browser Window

Do Login
    [Documentation]    执行登录操作
    ...    Arguments:
    ...    - username: 用户名
    ...    - password: 密码
    [Arguments]    ${username}    ${password}
    Wait Until Element Is Visible    id=user-name    timeout=${TIMEOUT}s
    Input Text    id=user-name    ${username}
    Input Text    id=password     ${password}
    Click Button  id=login-button

Validate Successful Login
    [Documentation]    验证登录成功，检查是否显示商品列表页面
    Wait Until Page Contains Element    css=.inventory_list    timeout=${TIMEOUT}s
    Capture Page Screenshot    success_{index}.png

Validate Unsuccessful Login
    [Documentation]    验证登录失败，检查是否显示错误提示
    Wait Until Page Contains Element    css=[data-test="error"]    timeout=${TIMEOUT}s
    Capture Page Screenshot    failure_{index}.png
