// Copyright (c) 2026 WSO2 LLC. (http://www.wso2.org) All Rights Reserved.
//
// WSO2 LLC. licenses this file to you under the Apache License,
// Version 2.0 (the "License"); you may not use this file except
// in compliance with the License.
// You may obtain a copy of the License at
//
// http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing,
// software distributed under the License is distributed on an
// "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
// KIND, either express or implied.  See the License for the
// specific language governing permissions and limitations
// under the License.
import ballerina/log;
import ballerina/test;

type ContactId record {
    string Id;
};

// The Bulk API insert tests create Contacts that are removed again by the AfterSuite in
// bulk_csv_delete.bal. If a previous run was aborted or failed half way, those Contacts stay in
// the shared test org and the Salesforce duplicate rules then reject the next run's inserts with
// DUPLICATES_DETECTED. Remove any such leftovers before the suite starts.
@test:BeforeSuite
function cleanupLeftoverBulkContacts() returns error? {
    log:printInfo("baseClient -> cleanup leftover bulk test Contacts");
    stream<ContactId, error?> leftovers = check baseClient->query(
        "SELECT Id FROM Contact WHERE Description LIKE 'Created_from_Ballerina_Sf_Bulk%'");
    string[] ids = [];
    check from ContactId c in leftovers
        do {
            ids.push(c.Id);
        };
    foreach string id in ids {
        error? result = baseClient->delete("Contact", id);
        if result is error {
            // Best effort: a failed cleanup must not hide the real test results.
            log:printWarn("Could not delete leftover Contact " + id + ": " + result.message());
        }
    }
    log:printInfo("Removed " + ids.length().toString() + " leftover bulk test Contact(s)");
}
