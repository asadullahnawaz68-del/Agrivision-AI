"""The parts that only run on AWS: photos in S3 (DD-05, AM-06) and secrets (NFR-05)."""

import boto3
import pytest
from botocore.stub import Stubber

from app.core.config import read_secrets
from app.core.storage import BucketStorage


@pytest.fixture
def aws():
    """aws("s3") returns a client that only accepts the calls that the test announces."""
    stubbers = []

    def _client(service: str):
        client = boto3.client(
            service, "ap-south-1", aws_access_key_id="test", aws_secret_access_key="test"
        )
        stubber = Stubber(client)
        stubber.activate()
        stubbers.append(stubber)
        return client, stubber

    yield _client
    for stubber in stubbers:
        stubber.assert_no_pending_responses()


def test_a_photo_is_saved_in_the_folder_of_the_user(aws):
    s3, expect = aws("s3")
    expect.add_response(
        "put_object",
        {},
        {"Bucket": "photos", "Key": "ab/1.jpg", "Body": b"x", "ContentType": "image/jpeg"},
    )
    assert BucketStorage(s3, "photos").save("ab", "1.jpg", b"x") == "ab/1.jpg"


def test_all_photos_of_one_user_are_deleted(aws):
    s3, expect = aws("s3")
    folder = {"Bucket": "photos", "Prefix": "ab/"}  # with the slash, so not the photos of "abc"
    expect.add_response(
        "list_objects_v2",
        {"Contents": [{"Key": "ab/1.jpg"}], "IsTruncated": True, "NextContinuationToken": "2"},
        folder,
    )
    expect.add_response("delete_object", {}, {"Bucket": "photos", "Key": "ab/1.jpg"})
    expect.add_response(
        "list_objects_v2",
        {"Contents": [{"Key": "ab/2.jpg"}], "IsTruncated": False},
        folder | {"ContinuationToken": "2"},
    )
    expect.add_response("delete_object", {}, {"Bucket": "photos", "Key": "ab/2.jpg"})
    BucketStorage(s3, "photos").delete_folder("ab")


def test_a_user_without_photos_can_be_deleted(aws):
    s3, expect = aws("s3")
    expect.add_response("list_objects_v2", {"IsTruncated": False})
    BucketStorage(s3, "photos").delete_folder("ab")


def test_secrets_become_settings(aws):
    ssm, expect = aws("ssm")
    expect.add_response(
        "get_parameters_by_path",
        {"Parameters": [{"Name": "/agrivision/mongodb_uri", "Value": "mongodb+srv://x"}]},
        {"Path": "/agrivision/", "WithDecryption": True},
    )
    assert read_secrets(ssm, "/agrivision/") == {"mongodb_uri": "mongodb+srv://x"}
